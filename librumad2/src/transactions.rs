//! Batched Matricula operations and their progress.
//!
//! A transaction describes one add, drop, or section change. [`run`] opens
//! Matricula, checks the student's current course list before every operation,
//! skips operations already in effect, and returns a final progress item for
//! each requested operation.

use anyhow::{anyhow, bail, Result};

use crate::flows::{self, Credentials};
use crate::puppet::Puppet;
use crate::screens::{
    typed_section, ClassifiedScreen, Dialog, MatriculaMode, MatriculaScreen, ScheduleCourse, Term,
    TuiScreen,
};

/// One kind of change made through Matricula.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum TransactionKind {
    /// Add a course section.
    Add,
    /// Remove an enrolled course.
    Drop,
    /// Move an enrolled course to another section.
    Change,
}

/// One Matricula operation to perform.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Transaction {
    /// Whether this operation adds, drops, or changes a section.
    pub kind: TransactionKind,
    /// Course abbreviation and number, for example `INSO 4101`.
    pub course_code: String,
    /// The target section for an add or change. For a drop this is not used.
    pub section: String,
}

/// Current status of one batched operation.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum OperationStatus {
    /// Waiting to be processed.
    Pending,
    /// Currently being sent to the remote screen.
    Running,
    /// Applied successfully and verified from the course list.
    Done,
    /// Already reflected by the remote course list, so it was not sent.
    Skipped,
    /// Rejected or not applied successfully.
    Failed,
    /// An add of a course already enrolled in a different section; left
    /// untouched unless section changes are allowed.
    SectionConflict,
}

/// Final or intermediate status for one [`Transaction`].
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct OperationProgress {
    /// The operation this status describes.
    pub operation: Transaction,
    /// Its current result state.
    pub status: OperationStatus,
    /// Remote or local detail explaining a failure, when available.
    pub message: Option<String>,
}

/// Compares course codes after removing whitespace and case differences.
fn same_course(a: &str, b: &str) -> bool {
    fn normalized(s: &str) -> String {
        s.chars()
            .filter(|c| !c.is_whitespace())
            .flat_map(char::to_uppercase)
            .collect()
    }
    normalized(a) == normalized(b)
}

/// Tests whether a transaction is already reflected in Matricula's course list.
/// Sections are compared on their bare numbers: a transaction section kept
/// with the search screen's decorations ("015L*") names the same section
/// the schedule table lists as "015".
fn is_in_effect(listed: &[ScheduleCourse], op: &Transaction) -> bool {
    let entry = listed
        .iter()
        .find(|c| same_course(&c.course, &op.course_code));
    match op.kind {
        TransactionKind::Drop => entry.is_none(),
        TransactionKind::Add | TransactionKind::Change => entry
            .map(|c| typed_section(&c.section) == typed_section(&op.section))
            .unwrap_or(false),
    }
}

/// Advances notices and Matricula modes until the Actions screen is
/// showing, then returns its current course list. Every non-`Actions`
/// mode leaves via its own `exit()` (course prompts via "FIN", the
/// section prompt via CAN), so one loop covers all of them.
async fn to_actions(p: &mut Puppet) -> Result<Vec<ScheduleCourse>> {
    for _ in 0..8 {
        let screen = p.wait_ready().await?;
        if let Some(Dialog::Notice {
            input_required: true,
            ..
        }) = &screen.dialog
        {
            p.continue_screen().await?;
            continue;
        }
        let TuiScreen::Matricula(m) = &screen.screen else {
            bail!("expected Matricula, got {:?}", screen.screen);
        };
        if matches!(m.mode, MatriculaMode::Actions { .. }) {
            return Ok(m.courses.clone());
        }
        p.exit().await?;
    }
    bail!("couldn't get back to Matricula's actions");
}

/// A rejected step leaves its real reason on screen as a notice overlay --
/// "*** Curso incorrecto ***" and friends, on top of the prompt that got
/// the input. Append it to the step's own error text so callers (and the
/// user) see the remote's reason, not only our local summary of the step.
fn with_remote_notice(error: anyhow::Error, screen: &ClassifiedScreen) -> anyhow::Error {
    match &screen.dialog {
        Some(Dialog::Notice { message, .. }) => anyhow!("{error:#}: {message}"),
        Some(Dialog::CourseRefusal { reasons, .. }) => {
            anyhow!("{error:#}: {}", reasons.join("; "))
        }
        _ => error,
    }
}

fn mode_label(mode: &MatriculaMode) -> &'static str {
    match mode {
        MatriculaMode::Actions { .. } => "the actions prompt",
        MatriculaMode::Altas => "the [Altas] course prompt",
        MatriculaMode::Bajas => "the [Bajas] course prompt",
        MatriculaMode::Cambio => "the [Cambio] course prompt",
        MatriculaMode::Section { .. } => "the section prompt",
    }
}

/// Lines newly drawn between two reads of the same screen. Rejections the
/// `*** ... ***` / `<< ... >>` patterns don't cover still reach the
/// terminal, and when dialog detection misses them this diff is the only
/// way their wording survives into the error.
fn newly_drawn_lines(before: &str, after: &str) -> String {
    // The VT pads columns and re-renders lines with shifted spacing:
    // compare (and report) on whitespace-collapsed text so a footer that
    // merely re-padded doesn't read as new output.
    let collapse = |line: &str| line.split_whitespace().collect::<Vec<_>>().join(" ");
    let seen: std::collections::HashSet<String> = before
        .lines()
        .map(collapse)
        .filter(|line| !line.is_empty())
        .collect();
    let fresh: Vec<String> = after
        .lines()
        .map(collapse)
        .filter(|line| !line.is_empty() && !seen.contains(line))
        .take(6)
        .collect();
    (!fresh.is_empty())
        .then(|| format!("; remote printed: {}", fresh.join(" | ")))
        .unwrap_or_default()
}

/// Runs all transactions and returns one final status per operation.
/// [on_update] sees every status change as it happens (Running, then the
/// final Skipped/SectionConflict/Done/Failed), so callers can show live
/// progress without waiting for the whole batch.
///
/// An add of a course already enrolled in another section would be rejected
/// by the remote (a course takes one section), so it is left untouched and
/// reported as [`OperationStatus::SectionConflict`] — unless
/// `allow_section_changes`, which turns such adds into section changes.
pub async fn run(
    p: &mut Puppet,
    operations: &[Transaction],
    term: Term,
    credentials: &Credentials,
    allow_section_changes: bool,
    mut on_update: impl FnMut(&OperationProgress),
) -> Result<Vec<OperationProgress>> {
    // E.g. "Semestre NO activo por el momento" on the term prompt.
    flows::run(p, crate::flows::Flow::Matriculate, Some(term), Some(credentials))
        .await?
        .or_err()
        .map_err(anyhow::Error::msg)?;

    let mut progress = operations
        .iter()
        .cloned()
        .map(|operation| OperationProgress {
            operation,
            status: OperationStatus::Pending,
            message: None,
        })
        .collect::<Vec<_>>();

    for item in &mut progress {
        let before = to_actions(p).await?;
        if is_in_effect(&before, &item.operation) {
            item.status = OperationStatus::Skipped;
            on_update(item);
            continue;
        }

        // Past the skip check, so a found course means another section.
        let enrolled_section = if item.operation.kind == TransactionKind::Add {
            before
                .iter()
                .find(|c| same_course(&c.course, &item.operation.course_code))
                .map(|c| c.section.clone())
        } else {
            None
        };
        if let Some(section) = enrolled_section.clone() {
            if !allow_section_changes {
                item.status = OperationStatus::SectionConflict;
                item.message = Some(format!("already enrolled in section {section}"));
                on_update(item);
                continue;
            }
        }

        if item.operation.kind != TransactionKind::Add
            && !before
                .iter()
                .any(|c| same_course(&c.course, &item.operation.course_code))
        {
            item.status = OperationStatus::Failed;
            item.message = Some(format!("not enrolled in {}", item.operation.course_code));
            on_update(item);
            continue;
        }

        // The remote changes an enrolled course through its change action;
        // an opted-in add of an enrolled course travels that path.
        let effective_kind = match (item.operation.kind, enrolled_section.is_some()) {
            (TransactionKind::Add, true) => TransactionKind::Change,
            (kind, _) => kind,
        };

        item.status = OperationStatus::Running;
        on_update(item);
        let op = &item.operation;
        let result: Result<()> = async {
            let started = p
                .act(async |m: &MatriculaScreen, s| match effective_kind {
                    TransactionKind::Add => m.start_add(s).await,
                    TransactionKind::Drop => m.start_drop(s).await,
                    TransactionKind::Change => m.start_change(s).await,
                })
                .await
                .map(drop);
            started.map_err(|e| with_remote_notice(e, p.screen()))?;

            // Snapshot the screen before submitting the code: whatever the
            // remote newly draws in response is the rejection wording,
            // whatever style it wears.
            let before_course = p.session().screen_text();
            let entered = p
                .act(async |m: &MatriculaScreen, s| m.enter_course(s, &op.course_code).await)
                .await
                .map(drop);
            entered.map_err(|e| with_remote_notice(e, p.screen()))?;

            // The answer's raw text, captured before any refresh can redraw
            // the transient rejection away.
            let after_course = p.session().screen_text();
            let mut screen = p.wait_ready().await?;
            // A settled screen that is neither the section prompt nor a
            // rejection can be a redraw beat early: the footer still reads
            // the course prompt while the section panel is in flight. One
            // refresh costs little and decides it.
            if matches!(&screen.screen, TuiScreen::Matricula(m)
                if !matches!(m.mode, MatriculaMode::Section { .. }))
                && !matches!(
                    screen.dialog,
                    Some(Dialog::Notice { .. } | Dialog::CourseRefusal { .. })
                )
            {
                screen = p.refresh().await?;
            }
            if let TuiScreen::Matricula(m) = &screen.screen {
                if matches!(m.mode, MatriculaMode::Section { .. }) {
                    let chosen = p
                        .act(async |m: &MatriculaScreen, s| m.choose_section(s, &op.section).await)
                        .await
                        .map(drop);
                    chosen.map_err(|e| with_remote_notice(e, p.screen()))?;
                } else if op.kind != TransactionKind::Drop {
                    return Err(with_remote_notice(
                        anyhow!(
                            "{} wasn't accepted (remote stayed on {}{})",
                            op.course_code,
                            mode_label(&m.mode),
                            newly_drawn_lines(&before_course, &after_course),
                        ),
                        screen,
                    ));
                }
            } else {
                let kind = format!("{:?}", screen.screen);
                let kind = kind.split(['(', ' ']).next().unwrap_or("another screen");
                return Err(with_remote_notice(
                    anyhow!(
                        "expected Matricula after entering {}, got {kind}{}",
                        op.course_code,
                        newly_drawn_lines(&before_course, &after_course),
                    ),
                    screen,
                ));
            }
            Ok(())
        }
        .await;

        match result {
            Ok(()) => {
                let after = to_actions(p).await?;
                if is_in_effect(&after, op) {
                    item.status = OperationStatus::Done;
                } else {
                    // The list says the change did not take; a notice on
                    // the current screen says why.
                    item.status = OperationStatus::Failed;
                    item.message = Some(format!(
                        "{:#}",
                        with_remote_notice(
                            anyhow!("{} wasn't applied", op.course_code),
                            p.screen(),
                        )
                    ));
                }
                on_update(item);
            }
            Err(e) => {
                // The step errored, but the remote may still have applied
                // the change — e.g. entering a course it already has shows
                // a notice and returns to Actions, which the step reads as
                // "wasn't accepted". The course list is the last word.
                match to_actions(p).await {
                    Ok(after) if is_in_effect(&after, op) => item.status = OperationStatus::Done,
                    Ok(_) | Err(_) => {
                        item.status = OperationStatus::Failed;
                        item.message = Some(format!("{e:#}"));
                    }
                }
                on_update(item);
            }
        }
    }
    Ok(progress)
}

#[cfg(test)]
mod tests {
    use super::{is_in_effect, with_remote_notice, Transaction, TransactionKind};
    use crate::screens::{classify, ScheduleCourse};
    use anyhow::anyhow;

    #[test]
    fn a_decorated_section_matches_the_list_on_its_number() {
        // A profile section straight from the search screen ("015L*")
        // names the section the course list carries as "015" -- the
        // decorations are real remote data, so they're kept right up
        // until the prompt gets its bare number.
        let listed = vec![ScheduleCourse {
            slot: "1".into(),
            course: "BIOL 3011L".into(),
            section: "015".into(),
            credits: "1".into(),
            status: "S".into(),
        }];
        let op = Transaction {
            kind: TransactionKind::Add,
            course_code: "BIOL 3011L".into(),
            section: "015L*".into(),
        };
        assert!(is_in_effect(&listed, &op));
    }

    #[test]
    fn the_remote_notice_shown_with_a_rejected_step_joins_the_error() {
        // Live behavior: a course code the remote rejects leaves a
        // "*** ... ***" rejection on top of the course prompt; that text
        // is the reason the user needs to see.
        let screen = classify(
            "SELECCION DE SECCIONES 2do Sem 2026-2027   ESTUDIANTE\n\
             Abreviatura y numero de curso  o  FIN   [Altas]\n\
             *** Curso incorrecto ***\n",
        );
        let error = with_remote_notice(anyhow!("CIIC 4656 wasn't accepted"), &screen);
        assert_eq!(
            format!("{error:#}"),
            "CIIC 4656 wasn't accepted: Curso incorrecto"
        );
    }

    #[test]
    fn a_course_refusal_shown_with_a_rejected_step_joins_the_error() {
        let screen = classify(include_str!(
            "../../screens/matricula/alta_prerrequisitos_dir.txt"
        ));
        let error = with_remote_notice(anyhow!("QUIM 5091 wasn't accepted"), &screen);
        assert_eq!(
            format!("{error:#}"),
            "QUIM 5091 wasn't accepted: NO es curso GRADO; \
             QUIM5091 * NO cumple con los prerrequisitos o correquisitos"
        );
    }

    #[test]
    fn errors_without_a_notice_on_screen_are_left_alone() {
        let screen = classify("SELECCION DE SECCIONES 2do Sem 2026-2027   ESTUDIANTE\n");
        let error = with_remote_notice(anyhow!("CIIC 4656 wasn't accepted"), &screen);
        assert_eq!(format!("{error:#}"), "CIIC 4656 wasn't accepted");
    }

    #[test]
    fn text_the_dialog_patterns_miss_survives_as_newly_drawn_lines() {
        // A rejection phrased without the `*** ... ***` / `<< ... >>`
        // markers, VT-padded and double-spaced: dialog detection can't see
        // it, the screen diff can — collapsed to readable spacing. The
        // footer re-rendered with different padding must not count as new.
        let before = "  SELECCION DE SECCIONES 2do Sem 2026-2027\n\
                      Abreviatura y numero de curso  o  FIN   [Altas]\n";
        let after = "  SELECCION DE SECCIONES 2do Sem 2026-2027\n\
                     Curso NO se ofrece:  HIST 3455\n\
                     Abreviatura y numero de curso o FIN    [Altas]\n";
        assert_eq!(
            super::newly_drawn_lines(before, after),
            "; remote printed: Curso NO se ofrece: HIST 3455"
        );
    }

    #[test]
    fn an_unchanged_screen_contributes_no_newly_drawn_lines() {
        let raw = "SELECCION DE SECCIONES 2do Sem 2026-2027\n";
        assert_eq!(super::newly_drawn_lines(raw, raw), "");
    }
}
