//! The live demo of X_eTaL-data-structures: the libraries embedded at
//! build time (build.rs), with the X_eTaL-libraries they may import,
//! served to xetal-play from a store in memory, so a program's `u_se<`
//! finds them in the browser.

pub mod drawn;
pub mod math;
pub mod render;
pub mod store;

/// A library as the site shows it.
pub struct Library {
    pub name: &'static str,
    pub summary: &'static str,
    pub alias: &'static str,
    pub source: &'static str,
    /// Its macro library (`Name.xtlm`), empty when it has none.
    pub macros: &'static str,
    /// Data files its demos build in (`i_nclude<`): name and text.
    pub data: &'static [(&'static str, &'static str)],
    /// Its reference page, rendered to HTML.
    pub docs: &'static str,
    /// `xetal type` of it, as its tests pin.
    pub types: &'static str,
    pub demos: &'static [Demo],
}

/// A demo program and its recorded output (tests/demo-NAME.out).
pub struct Demo {
    pub name: &'static str,
    pub source: &'static str,
    pub expected: &'static str,
    /// Recorded renderer output, shown immediately before a program runs.
    pub picture: Option<&'static str>,
    /// Offline antialiased image with quality caption, separate from quick output.
    pub presentation: Option<&'static str>,
}

impl Demo {
    /// The recorded PNG, usable in a gallery without its program-specific caption.
    pub fn presentation_image(&self) -> Option<&'static str> {
        self.presentation?.split_once("src=\"")?.1.split_once('"').map(|(url, _)| url)
    }
}

/// Prefer a finished scene when entering a library without naming a demo.
pub fn default_demo(lib: &Library) -> usize {
    lib.demos.iter().position(|d| d.name == "example" && d.presentation.is_some())
        .or_else(|| lib.demos.iter().position(|d| d.presentation.is_some())).unwrap_or(0)
}

/// Keep a polished reference visible, including on explicit diagnostic pages.
pub fn reference_demo(lib: &Library, index: usize) -> Option<&Demo> {
    lib.demos.get(index).filter(|d| d.presentation.is_some())
        .or_else(|| lib.demos.get(default_demo(lib)).filter(|d| d.presentation.is_some()))
}

/// The landing gallery leads directly to the programs behind these images.
/// (None here yet: no demo has a recorded presentation.)
pub const FEATURED_SCENES: &[(&str, &str, &str, &str)] = &[];

include!(concat!(env!("OUT_DIR"), "/catalog.rs"));

/// The libraries in groups, as the landing page and the README show
/// them (a test requires every library to be in exactly one).
pub const GROUPS: &[(&str, &[&str])] = &[
    ("Stacks and queues", &["Stack", "Queue", "Deque", "Ring"]),
    ("Lists", &["IndexedList"]),
    ("Priority queues", &["Heap"]),
    ("Disjoint sets", &["UnionFind"]),
    ("Graphs", &["GraphCSR"]),
    ("Abstractions", &["Rational", "Interval"]),
    ("Range queries", &["Prefix"]),
];

/// A program after macro expansion, as `xetal expand` gives it (the
/// system macros of X_eTaL's System.xtlm, and the macros of any
/// library in the store): `None` when nothing would change, the
/// expansion's error as text when it fails. The libraries' store must
/// be installed (store::install).
pub fn expansion(src: &str) -> Option<Result<String, String>> {
    match xetal_program::expanded_with("main.xtl", src, &xetal_macro::StoreLibraries) {
        Ok(e) if e.trim_end() == src.trim_end() => None,
        Ok(e) => Some(Ok(e)),
        Err(d) => Some(Err(d.to_string())),
    }
}

/// The lines of a program's expansion, each marked when it is not a
/// line of the program as written (what a macro call became), by the
/// longest common run of lines; `None` when nothing would change.
pub fn expansion_marked(src: &str) -> Option<Result<Vec<(String, bool)>, String>> {
    let e = match expansion(src)? {
        Ok(e) => e,
        Err(d) => return Some(Err(d)),
    };
    let a: Vec<&str> = src.trim_end().lines().collect();
    let b: Vec<&str> = e.trim_end().lines().collect();
    // lcs[i][j]: the longest common run of a[i..] and b[j..].
    let mut lcs = vec![vec![0usize; b.len() + 1]; a.len() + 1];
    for i in (0..a.len()).rev() {
        for j in (0..b.len()).rev() {
            lcs[i][j] = if a[i] == b[j] {
                lcs[i + 1][j + 1] + 1
            } else {
                lcs[i + 1][j].max(lcs[i][j + 1])
            };
        }
    }
    let (mut i, mut j, mut out) = (0, 0, Vec::new());
    while j < b.len() {
        if i < a.len() && a[i] == b[j] {
            out.push((b[j].to_string(), false));
            i += 1;
            j += 1;
        } else if i < a.len() && lcs[i + 1][j] >= lcs[i][j + 1] {
            i += 1;
        } else {
            out.push((b[j].to_string(), true));
            j += 1;
        }
    }
    Some(Ok(out))
}

/// The library named `name`.
pub fn library(name: &str) -> Option<&'static Library> {
    LIBRARIES.iter().find(|l| l.name == name)
}
