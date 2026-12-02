//! The app icon inside the app: the window icon bytes and the header image.

/// Side of the embedded icon, in pixels.
pub const ICON_SIZE: u32 = 128;

/// The icon as raw RGBA, written by `just icons` from assets/icons/tokenburn.svg, so
/// no image decoder is needed for it.
pub const ICON_RGBA: &[u8] = include_bytes!("../assets/tokenburn-128.rgba");

/// The app icon as an image handle, for the header. Built once: iced uploads a new
/// texture for every fresh RGBA handle, so one made per frame would re-upload it on
/// every redraw.
#[must_use]
pub fn image() -> iced::widget::image::Handle {
    static HANDLE: std::sync::OnceLock<iced::widget::image::Handle> = std::sync::OnceLock::new();
    HANDLE
        .get_or_init(|| iced::widget::image::Handle::from_rgba(ICON_SIZE, ICON_SIZE, ICON_RGBA))
        .clone()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_icon_is_square_rgba() {
        assert_eq!(ICON_RGBA.len(), (ICON_SIZE * ICON_SIZE * 4) as usize);
    }

    #[test]
    fn the_image_is_built_once() {
        // A fresh RGBA handle gets a fresh texture id; the cache must hand out the same one.
        assert_eq!(image(), image());
    }
}
