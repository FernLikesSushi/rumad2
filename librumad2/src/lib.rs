//! Standalone RUMAD-scraping library: `ssh` connects to and drives a
//! session, `screens` classifies its raw VT100 text into typed data.
//! Independent of Tauri; the app crate (`rumad-2`) wraps it in IPC commands.

pub mod config;
pub mod puppet;
pub mod screens;
pub mod ssh;
