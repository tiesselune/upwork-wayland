Upwork-wayland
==============

This project allows Upwork Screenshots to work under Wayland by replacing its GDK API calls.

It works on Gnome 49+ and KDE Plasma under wayland. On start, `upwork.sh` uses the first of `flameshot`, `spectacle`, `grim` and `gnome-screenshot` that takes a test screenshot, and doesn't start Upwork if none does. To use another tool, set the `UPWORK_SCREENSHOT_COMMAND` env variable; the output file path is appended to it.

Original code (Thank you so much BTW, this is a life-saver) by [@MarSoft](https://github.com/MarSoft).

Install dependencies, run `make`, then launch upwork with `./upwork.sh`, which redirects GDK calls to the compiled shared library.

Dependencies
------------

 - `gcc`
 - `glib`
 - `gdk-pixbuf`
 - `libx11`
 - `pkg-config`
 - a screenshot tool in `PATH`: [`flameshot`](https://flameshot.org/), `spectacle`, `grim` or `gnome-screenshot`
