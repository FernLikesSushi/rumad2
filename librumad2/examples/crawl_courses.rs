//! Crawls "Horario de cursos disponibles en Matricula" (MenuDespliegue 5 -> 6)
//! for every course offered in one semester, by searching each candidate
//! subject prefix and paging through its results with Enter.
//!
//!   cargo run -p librumad2 --example crawl_courses -- crawl data/prefixes.txt <semester 1-4> <out.json>
//!   cargo run -p librumad2 --example crawl_courses -- merge <out.json> <in.json>...
//!
//! The search has no wildcard (empty input is "Curso incorrecto") and
//! paging stops at the end of a subject, so a prefix list is required.

use std::collections::BTreeMap;
use std::time::Duration;

use anyhow::{bail, Context};
use librumad2::config;
use librumad2::screens::{self, ClassifiedScreen, Dialog, MenuKind, SearchKind, TuiScreen};
use librumad2::ssh::session::TuiSession;
use regex::Regex;
use serde::{Deserialize, Serialize};

/// One entry of `data/courses.json`.
#[derive(Clone, Serialize, Deserialize)]
struct Course {
    /// e.g. "HIST 3455" or "BIOL 3011L".
    code: String,
    title: String,
}

/// `data/courses.json`, sorted by `code`.
#[derive(Serialize, Deserialize)]
struct Registry {
    courses: Vec<Course>,
}

#[derive(Serialize, Deserialize)]
struct SemesterCrawl {
    term: String,
    subjects: Vec<String>,
    courses: Vec<Course>,
}

async fn settle(session: &mut TuiSession) -> anyhow::Result<ClassifiedScreen> {
    let mut classified = screens::classify(&session.screen_text());
    for _ in 0..20 {
        if !matches!(classified.dialog, Some(Dialog::Processing)) {
            break;
        }
        session.refresh().await?;
        classified = screens::classify(&session.screen_text());
    }
    Ok(classified)
}

fn rumad(c: &ClassifiedScreen) -> anyhow::Result<&dyn screens::RumadScreen> {
    c.screen.as_rumad_screen().context("screen is not interactive")
}

fn is_course_search(c: &ClassifiedScreen) -> bool {
    matches!(&c.screen, TuiScreen::Search(s) if s.search == SearchKind::HorarioCurso)
}

/// Connects and navigates to the course search prompt for `semester`.
async fn open_search(semester: &str) -> anyhow::Result<(TuiSession, ClassifiedScreen)> {
    let mut session = TuiSession::connect(
        (config::DEFAULT_HOST, config::SSH_PORT),
        config::DEFAULT_USERNAME,
        config::DEFAULT_PASSWORD,
        80,
        24,
    )
    .await?;
    let mut c = settle(&mut session).await?;
    for (key, expected) in [("5", MenuKind::MenuDespliegue), ("6", MenuKind::HorarioSemester)] {
        rumad(&c)?.select(&mut session, key).await?;
        c = settle(&mut session).await?;
        if !matches!(&c.screen, TuiScreen::Menu(m) if m.menu == expected) {
            bail!("expected {expected:?}, got {:?}", c.screen);
        }
    }
    rumad(&c)?.select(&mut session, semester).await?;
    c = settle(&mut session).await?;
    if !is_course_search(&c) {
        bail!("expected the course search prompt, got {:?}", c.screen);
    }
    Ok((session, c))
}

/// Searches one subject and pages through its results. Returns `None` if
/// the remote rejected the prefix ("Materia incorrecta").
async fn crawl_subject(
    session: &mut TuiSession,
    mut c: ClassifiedScreen,
    prefix: &str,
    term: &mut Option<String>,
) -> anyhow::Result<(ClassifiedScreen, Option<Vec<Course>>)> {
    let term_pattern = Regex::new(r"(?m)ESTADO DE SECCIONES\s+(.+?)\s*$").unwrap();
    rumad(&c)?.line(session, prefix).await?;
    c = settle(session).await?;
    if !matches!(c.screen, TuiScreen::CourseResults(_)) {
        if is_course_search(&c) {
            // The remote pauses on the rejection, then clears it and
            // redraws the prompt; input sent before that is discarded.
            for _ in 0..10 {
                if c.dialog.is_none() {
                    break;
                }
                session.refresh().await?;
                c = settle(session).await?;
            }
            if c.dialog.is_some() {
                bail!("{prefix}: rejection notice never cleared");
            }
            return Ok((c, None));
        }
        bail!("{prefix}: unexpected screen {:?}", c.screen);
    }
    let mut courses = Vec::new();
    let mut last_code = String::new();
    while let TuiScreen::CourseResults(results) = &c.screen {
        if term.is_none() {
            *term = term_pattern
                .captures(&session.screen_text())
                .map(|m| m[1].split_whitespace().collect::<Vec<_>>().join(" "));
        }
        // A course with many sections may span several pages.
        if results.course_code != last_code {
            last_code = results.course_code.clone();
            courses.push(Course {
                code: results.course_code.clone(),
                title: results.course_title.clone(),
            });
        }
        rumad(&c)?.continue_screen(session).await?;
        c = settle(session).await?;
    }
    if !is_course_search(&c) {
        bail!("{prefix}: paging ended on unexpected screen {:?}", c.screen);
    }
    Ok((c, Some(courses)))
}

async fn crawl(prefixes_path: &str, semester: &str, out: &str) -> anyhow::Result<()> {
    let prefixes: Vec<String> = std::fs::read_to_string(prefixes_path)?
        .split_whitespace()
        .map(|p| p.to_uppercase())
        .collect();
    let mut term = None;
    let mut subjects = Vec::new();
    let mut courses = Vec::new();
    let (mut session, mut c) = open_search(semester).await?;

    for prefix in &prefixes {
        let mut attempt = 0;
        loop {
            match crawl_subject(&mut session, c.clone(), prefix, &mut term).await {
                Ok((next, found)) => {
                    c = next;
                    if let Some(found) = found {
                        eprintln!("{prefix}: {} courses", found.len());
                        subjects.push(prefix.clone());
                        courses.extend(found);
                    } else {
                        eprintln!("{prefix}: invalid");
                    }
                    break;
                }
                Err(e) if attempt < 3 => {
                    attempt += 1;
                    eprintln!("{prefix}: {e:#}; reconnecting (attempt {attempt})");
                    session.close().await;
                    tokio::time::sleep(Duration::from_secs(5)).await;
                    (session, c) = open_search(semester).await?;
                }
                Err(e) => return Err(e),
            }
        }
    }
    session.close().await;

    let term = term.unwrap_or_else(|| format!("semester {semester}"));
    let crawl = SemesterCrawl { term, subjects, courses };
    std::fs::write(out, serde_json::to_string_pretty(&crawl)? + "\n")?;
    eprintln!("wrote {} courses for {} to {out}", crawl.courses.len(), crawl.term);
    Ok(())
}

fn merge(out: &str, inputs: &[String]) -> anyhow::Result<()> {
    let mut by_code: BTreeMap<String, Course> = BTreeMap::new();
    for input in inputs {
        let crawl: SemesterCrawl = serde_json::from_str(&std::fs::read_to_string(input)?)?;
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

#[tokio::main]
async fn main() -> anyhow::Result<()> {
    let args: Vec<String> = std::env::args().skip(1).collect();
    match args.first().map(String::as_str) {
        Some("crawl") if args.len() == 4 => crawl(&args[1], &args[2], &args[3]).await,
        Some("merge") if args.len() >= 3 => merge(&args[1], &args[2..]),
        _ => bail!("usage: crawl <prefixes.txt> <semester 1-4> <out.json> | merge <out.json> <in.json>..."),
    }
}
