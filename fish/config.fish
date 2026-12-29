if status is-interactive
    # Commands to run in interactive sessions can go here
end

if status is-login
    if test -z "$WAYLAND_DISPLAY"; and test (tty) = /dev/tty1
        exec niri --session
    end
end

# Created by `pipx` on 2026-12-16 18:01:18
set PATH $PATH /home/arvid/.local/bin
