//! Crate root for the project.
//!
//! Add modules and re-exports here as the project grows.

/// Project name from the `CARGO_PKG_NAME` package metadata.
pub const PROJECT_NAME: &str = env!("CARGO_PKG_NAME");

/// Returns a greeting message for the project.
///
/// This is a minimal example function. Remove or replace it with real logic.
#[must_use]
pub fn greet(name: &str) -> String {
    format!("Hello, {name}! Welcome to the project.")
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn greet_works() {
        assert_eq!(greet("world"), "Hello, world! Welcome to the project.");
    }
}
