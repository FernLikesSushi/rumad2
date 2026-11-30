//! Standalone RUMAD-scraping library: `ssh` connects to and drives a
//! session, `screens` classifies its raw VT100 text into typed data.
//! UI-independent; the Flutter app reaches it through `rumad2_ui/rust`.

pub mod config;
pub mod flows;
pub mod puppet;
pub mod screens;
pub mod ssh;
pub mod transactions;
