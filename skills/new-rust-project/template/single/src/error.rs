//! What can go wrong in this crate.

#[derive(Debug, thiserror::Error)]
pub enum {{Crate}}Error {
    #[error(transparent)]
    Io(#[from] std::io::Error),
}

pub type {{Crate}}Result<T = ()> = Result<T, {{Crate}}Error>;
