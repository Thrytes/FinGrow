#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

fn main() {
    #[cfg(debug_assertions)]
    std::panic::set_hook(Box::new(|info| {
        let location = info
            .location()
            .map(|l| format!("{}:{}", l.file(), l.line()))
            .unwrap_or_else(|| "unknown".to_string());
        let msg = format!("FinGrow Panic at {}\n", location);
        let panic_path = std::env::temp_dir().join(format!(
            "fingrow_desktop_panic_{}.log",
            std::process::id()
        ));
        let _ = std::fs::write(panic_path, msg);
    }));
    app_lib::run();
}
