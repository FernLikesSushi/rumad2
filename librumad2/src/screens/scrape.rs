//! Generic text-scraping helpers shared across screen types -- not tied to
//! any one `TuiScreen` variant.

use regex::Regex;
use serde::Serialize;
use std::sync::OnceLock;

use super::MenuOption;

#[derive(Debug, Clone, PartialEq, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct Meeting {
    /// ISO 8601 weekday number (Monday=1 .. Sunday=7).
    pub day: u8,
    /// Minutes since midnight, 24-hour -- see `parse_schedule`'s doc
    /// comment for the am/pm heuristic.
    /// 0 is midnight, 60 is 1:00am, 12*60=720 is noon, 13*60=780 is 1:00pm, etc.
    pub start_minutes: u32,
    pub end_minutes: u32,
}

fn schedule_pattern() -> &'static Regex {
    static PATTERN: OnceLock<Regex> = OnceLock::new();
    // Not anchored with `^` -- `course_results.rs` passes an already-
    // isolated column so a match there is at position 0 regardless, but
    // `confirmed_schedule.rs`'s rows aren't fixed-width (see its own doc
    // comment) and need to search for this span within a larger string.
    PATTERN.get_or_init(|| {
        Regex::new(r"(?i)([LMWJVS]+)\s+(\d{1,2}):(\d{2})\s*-\s*(\d{1,2}):(\d{2})\s*(am|pm)?")
            .unwrap()
    })
}

/// L=Lunes M=Martes W=Miercoles J=Jueves V=Viernes S=Sabado -- "W" stands
/// in for Miercoles since "M" is already Martes. Cross-checked against
/// `screens/matricula/horario_confirmado.txt` and `horario_estimado.txt`:
/// FILO4045's "LWV" and EDFI3645's "LW" there land on exactly the
/// Lunes/Miercoles/Viernes columns of the real weekly grid; "S" for
/// Sabado isn't itself exercised by either transcript but follows the
/// same pattern. Returned as an ISO 8601 weekday number (Monday=1).
fn iso_weekday(code: char) -> Option<u8> {
    match code.to_ascii_uppercase() {
        'L' => Some(1),
        'M' => Some(2),
        'W' => Some(3),
        'J' => Some(4),
        'V' => Some(5),
        'S' => Some(6),
        _ => None,
    }
}

fn resolve_hour(hour: u32, force_pm: bool) -> u32 {
    if hour == 12 {
        12
    } else if force_pm {
        hour + 12
    } else {
        hour
    }
}

/// Parses `schedule` (e.g. "MJ       8:00- 9:15", "LWV     12:15- 1:05pm")
/// into one `Meeting` per day letter. "Por acuerdo" (by arrangement) and
/// anything else that doesn't match yields an empty list.
///
/// Only one am/pm marker ever appears, trailing the end time, and doesn't
/// always apply to the start time too -- e.g. "10:15- 1:05pm" (a real
/// `horario_resultados_laboratorio.txt` row) is 10:15am-1:05pm, not
/// 10:15pm, and "10:30-12:20pm" is 10:30am-12:20pm,
/// not 10:30pm. Resolved by first resolving the end hour (the marker, if
/// any, always applies there; `hour == 12` always means noon regardless of
/// the marker), then applying that same marker to the start hour only if
/// doing so keeps start <= end -- otherwise the start stays in its
/// unmarked form. Verified against every schedule string in
/// `course_results.rs`'s and `confirmed_schedule.rs`'s real transcripts.
pub(super) fn parse_schedule(schedule: &str) -> Vec<Meeting> {
    let Some(captures) = schedule_pattern().captures(schedule) else {
        return Vec::new();
    };
    let (start_minutes, end_minutes) = resolve_range(
        [&captures[2], &captures[3], &captures[4], &captures[5]],
        captures.get(6).map(|m| m.as_str()),
    );
    let days = &captures[1];

    days.chars()
        .filter_map(iso_weekday)
        .map(|day| Meeting {
            day,
            start_minutes,
            end_minutes,
        })
        .collect()
}

/// Parses a bare time range with no day letters, e.g. the weekly grid's
/// "12:30- 2:20 pm" period cells, with `parse_schedule`'s am/pm rule.
pub(super) fn parse_time_range(text: &str) -> Option<(u32, u32)> {
    static PATTERN: OnceLock<Regex> = OnceLock::new();
    let pattern = PATTERN.get_or_init(|| {
        Regex::new(r"(?i)(\d{1,2}):(\d{2})\s*-\s*(\d{1,2}):(\d{2})\s*(am|pm)?").unwrap()
    });
    let c = pattern.captures(text)?;
    Some(resolve_range(
        [&c[1], &c[2], &c[3], &c[4]],
        c.get(5).map(|m| m.as_str()),
    ))
}

/// Start/end hour and minute digits plus the trailing marker, as minutes
/// since midnight.
fn resolve_range([sh, sm, eh, em]: [&str; 4], marker: Option<&str>) -> (u32, u32) {
    let num = |s: &str| s.parse::<u32>().unwrap_or(0);
    let marker_pm = marker.is_some_and(|m| m.eq_ignore_ascii_case("pm"));
    let end = resolve_hour(num(eh), marker_pm) * 60 + num(em);
    let start_with_marker = resolve_hour(num(sh), marker_pm) * 60 + num(sm);
    let start = if marker_pm && start_with_marker <= end {
        start_with_marker
    } else {
        resolve_hour(num(sh), false) * 60 + num(sm)
    };
    (start, end)
}

/// Locates the day-letters+time-range span within `text` (if any) and
/// splits it into the text before, the parsed `Meeting`s, and the text
/// after -- for screens where the schedule isn't already isolated into
/// its own fixed column (`confirmed_schedule.rs`).
pub(super) fn split_schedule(text: &str) -> Option<(&str, Vec<Meeting>, &str)> {
    let m = schedule_pattern().find(text)?;
    let meetings = parse_schedule(m.as_str());
    Some((text[..m.start()].trim(), meetings, text[m.end()..].trim()))
}

fn option_pattern() -> &'static Regex {
    static PATTERN: OnceLock<Regex> = OnceLock::new();
    // Matches menu lines like "   2.  Seleccion de Secciones  (Matricula)"
    // or "0.  SALIR DEL SISTEMA" -- the numbering style used throughout
    // the real SISTEMA ESTUDIANTIL COLEGIAL screens.
    PATTERN.get_or_init(|| Regex::new(r"(?m)^\s*(\d+)\.\s+(.+?)\s*$").unwrap())
}

pub(super) fn scrape_options(raw: &str) -> Vec<MenuOption> {
    option_pattern()
        .captures_iter(raw)
        .map(|c| MenuOption {
            key: c[1].to_string(),
            label: c[2].trim().to_string(),
        })
        .collect()
}

/// Scrapes "KEY=Label" style options, e.g. "1=1er Sem,   2=2do Sem,   3=1er
/// Verano o Verano Extendido" or "A=Alta  B=Baja  ...  O=CodigoReservar
/// S=Salir". Options aren't reliably separated by any fixed run of
/// whitespace (most are double-spaced, but "CodigoReservar S=Salir" is
/// single-spaced), so this scans word by word instead of splitting on
/// spacing: any word containing "=" starts a new option, and every word
/// after it (until the next "="-word) is appended to that option's label.
pub(super) fn scrape_equals_options(raw: &str) -> Vec<MenuOption> {
    let mut options = Vec::new();
    for line in raw.lines() {
        let mut current: Option<(&str, Vec<&str>)> = None;
        for word in line.split_whitespace() {
            if let Some((key, rest)) = word.split_once('=') {
                if !key.is_empty() {
                    if let Some((key, words)) = current.take() {
                        push_equals_option(&mut options, key, words);
                    }
                    current = Some((key, if rest.is_empty() { vec![] } else { vec![rest] }));
                    continue;
                }
            }
            if let Some((_, words)) = current.as_mut() {
                words.push(word);
            }
        }
        if let Some((key, words)) = current.take() {
            push_equals_option(&mut options, key, words);
        }
    }
    options
}

fn push_equals_option(options: &mut Vec<MenuOption>, key: &str, words: Vec<&str>) {
    let label = words.join(" ");
    let label = label.trim_end_matches(',').trim();
    if !label.is_empty() {
        options.push(MenuOption {
            key: key.to_string(),
            label: label.to_string(),
        });
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn schedule_ending_at_noon_does_not_push_start_into_pm() {
        // Regression: end_hour == 12 was excluded from the old
        // "crosses noon" check, so the pm marker got applied to both
        // ends and 10:30am became 10:30pm. FISI3171 section 040 on a
        // real transcript: "LW      10:30-12:20pm".
        let meetings = parse_schedule("LW      10:30-12:20pm");
        assert_eq!(
            meetings,
            vec![
                Meeting {
                    day: 1,
                    start_minutes: 10 * 60 + 30,
                    end_minutes: 12 * 60 + 20
                },
                Meeting {
                    day: 3,
                    start_minutes: 10 * 60 + 30,
                    end_minutes: 12 * 60 + 20
                },
            ]
        );
    }
}
