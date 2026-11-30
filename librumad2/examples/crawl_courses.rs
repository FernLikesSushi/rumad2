//! Crawls "Horario de cursos disponibles en Matricula" (MenuDespliegue 5 -> 6)
//! for every course offered in one semester, by searching each candidate
//! subject prefix and paging through its results with Enter.
//!
//!   cargo run -p librumad2 --example crawl_courses -- crawl data/prefixes.txt <semester 1-4> <out.json>
//!   cargo run -p librumad2 --example crawl_courses -- merge <out.json> <in.json>...
//!
//! `crawl` writes one [`SemesterCrawl`] per semester; `merge` combines several
//! of those into the deduplicated [`Registry`] (`data/courses.json`).
//!
//! The search has no wildcard (empty input is "Curso incorrecto") and
//! paging stops at the end of a subject, so a prefix list is required.
//!
//! Navigation goes through each screen's own methods via `Puppet::act`
//! (`MenuScreen::open_course_search`, `SearchScreen::search_course`, ...)
//! rather than raw keystrokes.

use std::collections::BTreeMap;
use std::time::Duration;

use anyhow::{bail, ensure, Context};
use librumad2::puppet::Puppet;
use librumad2::screens::{ClassifiedScreen, MenuScreen, SearchKind, SearchScreen, Term, TuiScreen};
use serde::{Deserialize, Serialize};

/// How long to wait out "Programa en Proceso" after each action.
const SETTLE_TIMEOUT: Duration = Duration::from_secs(120);
/// Max refreshes waiting for a rejection notice to clear.
const REJECTION_POLLS: usize = 10;
/// Reconnect attempts per prefix before giving up on the whole crawl.
const MAX_RETRIES: usize = 3;
const RETRY_DELAY: Duration = Duration::from_secs(5);

/// One entry of `data/courses.json`.
#[derive(Clone, Serialize, Deserialize)]
struct Course {
    /// e.g. "HIST 3455" or "BIOL 3011L".
    code: String,
    title: String,
    /// Term it was crawled from, e.g. "1er Sem 2026-2027". In the merged
    /// registry, the term of the first input that listed it.
    #[serde(default)]
    term: String,
}

/// Output of one `crawl` run.
#[derive(Serialize, Deserialize)]
struct SemesterCrawl {
    /// The courses' term, or "semester N" if no prefix returned results.
    term: String,
    /// Prefixes the remote accepted, in crawl order.
    subjects: Vec<String>,
    courses: Vec<Course>,
}

/// `data/courses.json`, sorted by `code`.
#[derive(Serialize, Deserialize)]
struct Registry {
    courses: Vec<Course>,
}

#[tokio::main]
async fn main() -> anyhow::Result<()> {
    let args: Vec<String> = std::env::args().skip(1).collect();
    match args.first().map(String::as_str) {
        Some("crawl") if args.len() == 4 => crawl(&args[1], &args[2], &args[3]).await,
        Some("merge") if args.len() >= 3 => merge(&args[1], &args[2..]),
        _ => bail!(
            "usage: crawl <prefixes.txt> <semester 1-4> <out.json> | merge <out.json> <in.json>..."
        ),
    }
}

// --- crawl ---------------------------------------------------------------

/// Crawls every prefix in `prefixes_path` for `semester` and writes a
/// [`SemesterCrawl`] to `out`.
async fn crawl(prefixes_path: &str, semester: &str, out: &str) -> anyhow::Result<()> {
    // Parsed before connecting, so a bad argument fails fast.
    let term = parse_term(semester)?;
    let prefixes: Vec<String> = std::fs::read_to_string(prefixes_path)
        .with_context(|| format!("reading {prefixes_path}"))?
        .split_whitespace()
        .map(str::to_uppercase)
        .collect();

    let mut subjects = Vec::new();
    let mut courses = Vec::new();
    let mut p = open_search(term).await?;
    for prefix in &prefixes {
        // Retries reconnect from scratch: close, pause, navigate back.
        let mut attempt = 0;
        let found = loop {
            match crawl_subject(&mut p, prefix).await {
                Ok(found) => break found,
                Err(e) if attempt < MAX_RETRIES => {
                    attempt += 1;
                    eprintln!("{prefix}: {e:#}; reconnecting (attempt {attempt})");
                    p.close().await;
                    tokio::time::sleep(RETRY_DELAY).await;
                    p = open_search(term).await?;
                }
                Err(e) => {
                    p.close().await;
                    return Err(e);
                }
            }
        };
        match found {
            Some(found) => {
                eprintln!("{prefix}: {} courses", found.len());
                subjects.push(prefix.clone());
                courses.extend(found);
            }
            None => eprintln!("{prefix}: invalid"),
        }
    }
    p.close().await;

    let crawl = SemesterCrawl {
        term: courses
            .first()
            .map(|c| c.term.clone())
            .unwrap_or_else(|| format!("semester {semester}")),
        subjects,
        courses,
    };
    std::fs::write(out, serde_json::to_string_pretty(&crawl)? + "\n")?;
    eprintln!(
        "wrote {} courses for {} to {out}",
        crawl.courses.len(),
        crawl.term
    );
    Ok(())
}

/// Searches one subject and pages through its results, leaving `p` back on
/// the search prompt. Returns `None` if the remote rejected the prefix
/// ("Materia incorrecta").
async fn crawl_subject(p: &mut Puppet, prefix: &str) -> anyhow::Result<Option<Vec<Course>>> {
    search(p, prefix).await?;
    if !matches!(p.screen().screen, TuiScreen::CourseResults(_)) {
        p.expect("the course search prompt", is_course_search)?;
        await_rejection_cleared(p, prefix).await?;
        return Ok(None);
    }

    let mut courses: Vec<Course> = Vec::new();
    while let TuiScreen::CourseResults(results) = &p.screen().screen {
        // A course with many sections may span several pages.
        if courses.last().map(|last| &last.code) != Some(&results.course_code) {
            courses.push(Course {
                code: results.course_code.clone(),
                title: results.course_title.clone(),
                term: results.term.clone(),
            });
        }
        p.continue_screen().await?;
    }
    p.expect("the course search prompt after paging", is_course_search)?;
    Ok(Some(courses))
}

/// Searches `prefix`. Uses `send_act` + `wait_ready` rather than `act` to
/// report when the remote shows "Programa en Proceso", which can take a
/// while for a large subject.
async fn search(p: &mut Puppet, prefix: &str) -> anyhow::Result<()> {
    p.send_act(async |search: &SearchScreen, s| search.search_course(s, prefix).await)
        .await?;
    if p.is_processing() {
        eprintln!("{prefix}: remote is processing...");
    }
    p.wait_ready().await?;
    Ok(())
}

/// Waits for a rejection notice over the search prompt to clear. The remote
/// pauses on it, then redraws the prompt; input sent before that is discarded.
async fn await_rejection_cleared(p: &mut Puppet, prefix: &str) -> anyhow::Result<()> {
    for _ in 0..REJECTION_POLLS {
        if p.screen().dialog.is_none() {
            return Ok(());
        }
        p.refresh().await?;
    }
    ensure!(
        p.screen().dialog.is_none(),
        "{prefix}: rejection notice never cleared"
    );
    Ok(())
}

// --- navigation ----------------------------------------------------------

/// Connects and navigates MainMenu -> MenuDespliegue -> HorarioSemester ->
/// the course search prompt for `term`. Each `act` fails if the remote
/// isn't on the screen that method belongs to.
async fn open_search(term: Term) -> anyhow::Result<Puppet> {
    let mut p = Puppet::connect(SETTLE_TIMEOUT).await?;
    p.act(async |menu: &MenuScreen, s| menu.open_more_info(s).await)
        .await?;
    p.act(async |menu: &MenuScreen, s| menu.open_course_search(s).await)
        .await?;
    p.act(async |menu: &MenuScreen, s| menu.choose_term(s, term).await)
        .await?;
    p.expect("the course search prompt", is_course_search)?;
    Ok(p)
}

fn is_course_search(c: &ClassifiedScreen) -> bool {
    matches!(&c.screen, TuiScreen::Search(s) if s.search == SearchKind::HorarioCurso)
}

/// The `<semester 1-4>` argument, numbered like the remote's own semester
/// prompt ("1=1erVer 2=1erSem 3=2doSem 4=2doVer").
fn parse_term(semester: &str) -> anyhow::Result<Term> {
    Ok(match semester {
        "1" => Term::FirstSummer,
        "2" => Term::FirstSemester,
        "3" => Term::SecondSemester,
        "4" => Term::SecondSummer,
        _ => bail!("semester must be 1-4 (1=1erVer 2=1erSem 3=2doSem 4=2doVer), got {semester:?}"),
    })
}

// --- merge ---------------------------------------------------------------

/// Merges `inputs` (each a [`SemesterCrawl`]) into a [`Registry`] at `out`.
/// On duplicate codes, the first input's entry wins.
fn merge(out: &str, inputs: &[String]) -> anyhow::Result<()> {
    let mut by_code: BTreeMap<String, Course> = BTreeMap::new();
    for input in inputs {
        let text = std::fs::read_to_string(input).with_context(|| format!("reading {input}"))?;
        let crawl: SemesterCrawl =
            serde_json::from_str(&text).with_context(|| format!("parsing {input}"))?;
        for course in crawl.courses {
            by_code.entry(course.code.clone()).or_insert(course);
        }
    }
    let registry = Registry {
        courses: by_code.into_values().collect(),
    };
    std::fs::write(out, serde_json::to_string_pretty(&registry)? + "\n")?;
    eprintln!("wrote {} courses to {out}", registry.courses.len());
    Ok(())
}
