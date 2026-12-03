// Release builds on Windows are GUI-subsystem apps (no console window).
#![cfg_attr(all(windows, not(debug_assertions)), windows_subsystem = "windows")]

use std::sync::OnceLock;

use clap::Parser;
use iced::{Settings, Task};
use tokenburn_core::{Currency, Query, ThemeChoice};
use tokenburn_gui::state::AUTO_REFRESH;
use tokenburn_gui::{Args, Message, TokenBurn};

/// Initial query, theme and currency from the command line (read once by `boot`).
static INITIAL: OnceLock<(Query, Option<ThemeChoice>, Option<Currency>)> = OnceLock::new();

fn main() -> iced::Result {
    // Handles --help / --version before any window is created.
    let args = Args::parse();
    if args.list_themes {
        println!("{}", tokenburn_core::SYSTEM_THEME_NAME);
        for name in tokenburn_core::THEME_NAMES {
            println!("{name}");
        }
        return Ok(());
    }
    if args.list_currencies {
        for c in tokenburn_core::CURRENCIES {
            println!("{:<4}{}", c.code, c.name);
        }
        return Ok(());
    }
    let _ = INITIAL.set((args.query(), args.theme, args.currency));

    tracing_subscriber::fmt::init();

    iced::application(boot, TokenBurn::update, TokenBurn::view)
        .title("TokenBurn — AI token usage")
        .theme(|state: &TokenBurn| state.iced_theme())
        .subscription(subscription)
        .settings(Settings {
            default_text_size: iced::Pixels(14.0),
            ..Default::default()
        })
        .window(window_settings())
        .centered()
        .run()
}

/// Boot function — initial state plus the first load.
fn boot() -> (TokenBurn, Task<Message>) {
    let (query, theme, currency) = INITIAL.get().copied().unwrap_or_default();
    let mut state = TokenBurn::with_query(query);
    state.persist = true;
    match theme {
        // An explicit --theme is remembered.
        Some(ThemeChoice::System) => state.set_follow_system(),
        Some(ThemeChoice::Preset(i)) => state.set_theme(i),
        None => state.apply_theme_choice(tokenburn_core::settings::load().theme_choice()),
    }
    // The user's own exchange rates, then the currency: an explicit --currency is
    // remembered like --theme, otherwise the saved one is used.
    let settings = tokenburn_core::settings::load();
    state.input_price = settings.input_price();
    state.limits = settings.limits.clone();
    state.limit_inputs = tokenburn_gui::state::limit_texts(&state.limits);
    state.rates = settings.rates;
    match currency {
        Some(c) => state.set_currency(tokenburn_core::features::currency::index_of(c.code)),
        None => state.currency = tokenburn_core::settings::currency(),
    }
    let task = state.reload();
    (state, task)
}

fn subscription(state: &TokenBurn) -> iced::Subscription<Message> {
    // Always on: the numbers track live sessions.
    let auto_refresh = iced::Subscription::run(auto_refresh_stream);
    // Spinner animation only while a load is in flight.
    let animation = if state.is_loading {
        iced::Subscription::run(animation_tick_stream)
    } else {
        iced::Subscription::none()
    };
    // Display frames only while a chart animation is running, so an idle window
    // costs nothing.
    let frames = if state.is_animating() {
        iced::window::frames().map(Message::Frame)
    } else {
        iced::Subscription::none()
    };
    // Poll the OS light/dark setting only while following it.
    let system_theme = if state.follow_system {
        iced::Subscription::run(system_theme_stream)
    } else {
        iced::Subscription::none()
    };
    iced::Subscription::batch([auto_refresh, animation, frames, system_theme])
}

/// Emits `SystemThemeTick` every 3 s (only subscribed while following the system).
fn system_theme_stream() -> impl futures::Stream<Item = Message> {
    futures::stream::unfold((), |()| async {
        std::thread::sleep(std::time::Duration::from_secs(3));
        Some((Message::SystemThemeTick, ()))
    })
}

/// Emits `AutoRefresh` every [`AUTO_REFRESH`]. Blocking sleep is fine: Iced runs
/// each subscription on its own worker thread.
fn auto_refresh_stream() -> impl futures::Stream<Item = Message> {
    futures::stream::unfold((), |()| async {
        std::thread::sleep(AUTO_REFRESH);
        Some((Message::AutoRefresh, ()))
    })
}

/// Emits `AnimationTick` at ~10 fps.
fn animation_tick_stream() -> impl futures::Stream<Item = Message> {
    futures::stream::unfold((), |()| async {
        std::thread::sleep(std::time::Duration::from_millis(100));
        Some((Message::AnimationTick, ()))
    })
}

/// `"WxH"` → a size (`TOKENBURN_GUI_SIZE=420x800` opens the window phone-shaped, handy
/// for trying the narrow and medium layouts). Anything else, or a size below the
/// minimum, is ignored.
fn parse_size(v: Option<&str>) -> Option<iced::Size> {
    let (w, h) = v?.split_once(['x', 'X'])?;
    let (w, h): (f32, f32) = (w.trim().parse().ok()?, h.trim().parse().ok()?);
    (w >= 320.0 && h >= 420.0 && w <= 10_000.0 && h <= 10_000.0).then(|| iced::Size::new(w, h))
}

/// The window icon (title bar and taskbar on Windows, X11): raw RGBA written by
/// `just icons` from assets/icons/tokenburn.svg.
const ICON_RGBA: &[u8] = tokenburn_gui::brand::ICON_RGBA;
const ICON_SIZE: u32 = tokenburn_gui::brand::ICON_SIZE;

/// Window settings shared by every platform.
///
/// On Linux the `application_id` becomes the Wayland `app_id` and the X11
/// `WM_CLASS`. It must match the basename of the installed `.desktop` file
/// (`io.github.sorinirimies.TokenBurn.desktop`) so compositors/panels show the right icon and
/// group windows correctly on both Wayland and X11.
fn window_settings() -> iced::window::Settings {
    iced::window::Settings {
        size: parse_size(std::env::var("TOKENBURN_GUI_SIZE").ok().as_deref())
            .unwrap_or(iced::Size::new(1200.0, 760.0)),
        // Small enough for the narrow layout (and a phone-shaped window), no smaller.
        min_size: Some(iced::Size::new(320.0, 420.0)),
        icon: iced::window::icon::from_rgba(ICON_RGBA.to_vec(), ICON_SIZE, ICON_SIZE).ok(),
        #[cfg(target_os = "linux")]
        platform_specific: iced::window::settings::PlatformSpecific {
            application_id: tokenburn_gui::brand::APP_ID.to_string(),
            ..Default::default()
        },
        ..Default::default()
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn icon_blob_is_64x64_rgba() {
        assert_eq!(ICON_RGBA.len(), (ICON_SIZE * ICON_SIZE * 4) as usize);
        assert!(iced::window::icon::from_rgba(ICON_RGBA.to_vec(), ICON_SIZE, ICON_SIZE).is_ok());
    }

    #[test]
    fn the_size_override_is_parsed_and_sanity_checked() {
        assert_eq!(
            parse_size(Some("420x800")),
            Some(iced::Size::new(420.0, 800.0))
        );
        assert_eq!(
            parse_size(Some(" 700 X 500 ")),
            Some(iced::Size::new(700.0, 500.0))
        );
        for bad in [
            None,
            Some(""),
            Some("big"),
            Some("100x100"),
            Some("420"),
            Some("axb"),
            Some("99999x800"),
        ] {
            assert_eq!(parse_size(bad), None, "{bad:?}");
        }
    }

    #[test]
    fn window_has_icon_and_minimum_size() {
        let s = window_settings();
        assert!(s.icon.is_some());
        assert!(s.min_size.is_some());
    }
}
