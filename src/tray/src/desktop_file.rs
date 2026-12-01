//! Find the desktop file needed to run Packarch-Update from the terminal

use anyhow::Context;
use std::env;
use std::fs::File;
use std::path::PathBuf;

pub fn get_desktop_file() -> anyhow::Result<PathBuf> {
    let paths = [
        env::var_os("XDG_DATA_HOME")
            .map(|path| PathBuf::from(path).join("applications/packarch-update.desktop")),
        env::var_os("HOME")
            .map(|path| PathBuf::from(path).join(".local/share/applications/packarch-update.desktop")),
        // Purposely only searching the first XDG_DATA_DIRS entry for simplification
        // This can be updated if this ever becomes an issue
        env::var_os("XDG_DATA_DIRS").map(|path| {
            PathBuf::from(path.to_string_lossy().split(':').next().unwrap_or(""))
                .join("applications/packarch-update.desktop")
        }),
        Some(PathBuf::from(
            "/usr/local/share/applications/packarch-update.desktop",
        )),
        Some(PathBuf::from("/usr/share/applications/packarch-update.desktop")),
    ];

    paths
        .into_iter()
        .flatten()
        .find_map(|path| File::open(&path).ok().map(|_| path))
        .context("Failed to access the desktop file")
}
