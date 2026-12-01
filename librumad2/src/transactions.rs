//! Batched Matricula operations and their progress.
//!
//! A transaction describes one add, drop, or section change. [`run`] opens
//! Matricula, checks the student's current course list before every operation,
//! skips operations already in effect, and returns a final progress item for
//! each requested operation.

use anyhow::{bail, Result};

use crate::flows::{self, Credentials};
use crate::puppet::Puppet;
use crate::screens::{Dialog, MatriculaMode, MatriculaScreen, ScheduleCourse, Term, TuiScreen};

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
fn is_in_effect(listed: &[ScheduleCourse], op: &Transaction) -> bool {
    let entry = listed
        .iter()
        .find(|c| same_course(&c.course, &op.course_code));
    match op.kind {
        TransactionKind::Drop => entry.is_none(),
        TransactionKind::Add | TransactionKind::Change => {
            entry.map(|c| c.section == op.section).unwrap_or(false)
        }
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
    flows::run(p, crate::flows::Flow::Matriculate, term, Some(credentials)).await?;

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
            p.act(async |m: &MatriculaScreen, s| match effective_kind {
                TransactionKind::Add => m.start_add(s).await,
                TransactionKind::Drop => m.start_drop(s).await,
                TransactionKind::Change => m.start_change(s).await,
            })
            .await?;

            p.act(async |m: &MatriculaScreen, s| m.enter_course(s, &op.course_code).await)
                .await?;

            let screen = p.wait_ready().await?;
            if let TuiScreen::Matricula(m) = &screen.screen {
                if matches!(m.mode, MatriculaMode::Section { .. }) {
                    p.act(async |m: &MatriculaScreen, s| m.choose_section(s, &op.section).await)
                        .await?;
                } else if op.kind != TransactionKind::Drop {
                    bail!("{} wasn't accepted", op.course_code);
                }
            } else {
                bail!("expected Matricula after entering {}", op.course_code);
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
                    item.status = OperationStatus::Failed;
                    item.message = Some(format!("{} wasn't applied", op.course_code));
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
