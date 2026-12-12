//@ pragma UseQApplication
import Quickshell
import "services"

ShellRoot {
    Theme {
        id: theme
    }

    AudioService {
        id: audio
    }

    NetworkService {
        id: net
    }

    MpdService {
        id: mpd
    }

    Bar {
        theme: theme
        audio: audio
        net: net
        mpd: mpd
    }

    Osd {
        theme: theme
        audio: audio
    }
}
