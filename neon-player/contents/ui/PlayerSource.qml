pragma ComponentBehavior: Bound
import QtQuick
import org.kde.plasma.private.mpris as Mpris

Item {
    id: source

    property bool ignoreBrowsers: false
    property var ignoredNames: []
    property string preferredName: ""

    Mpris.Mpris2Model { id: mpris }
    readonly property var player: noPlayerSelected ? null : mpris.currentPlayer
    readonly property bool hasPlayer: !!player
    readonly property bool playing: hasPlayer && player.playbackStatus === Mpris.PlaybackStatus.Playing
    readonly property bool paused: hasPlayer && player.playbackStatus === Mpris.PlaybackStatus.Paused
    readonly property string track: hasPlayer ? (player.track || "") : ""
    readonly property string artist: hasPlayer ? (player.artist || "") : ""
    readonly property string album: hasPlayer ? (player.album || "") : ""
    readonly property string artUrl: hasPlayer ? (player.artUrl || "") : ""
    readonly property string identity: hasPlayer ? (player.identity || "") : ""
    readonly property real lengthUs: hasPlayer ? Math.max(0, player.length) : 0
    readonly property real positionUs: hasPlayer ? Math.max(0, player.position) : 0
    readonly property bool canControl: hasPlayer && player.canControl
    readonly property bool canGoNext: hasPlayer && player.canGoNext
    readonly property bool canGoPrevious: hasPlayer && player.canGoPrevious
    readonly property bool canRaise: hasPlayer && player.canRaise
    readonly property bool canSeek: hasPlayer && player.canSeek && lengthUs > 0
    readonly property bool canShuffle: canControl && player.shuffle !== Mpris.ShuffleStatus.Unknown
    readonly property bool shuffleOn: hasPlayer && player.shuffle === Mpris.ShuffleStatus.On
    readonly property bool canLoop: canControl && player.loopStatus !== Mpris.LoopStatus.Unknown
    readonly property string loopMode: !hasPlayer ? ""
                                     : player.loopStatus === Mpris.LoopStatus.None ? "none"
                                     : player.loopStatus === Mpris.LoopStatus.Playlist ? "playlist"
                                     : player.loopStatus === Mpris.LoopStatus.Track ? "track"
                                     : ""
    // -1 = not reported
    readonly property real volume: hasPlayer ? player.volume : -1
    readonly property bool hasVolume: canControl && volume >= 0

    readonly property var openPlayerNames: {
        const names = [];
        for (let i = 0; i < playerList.count; i++) {
            const e = playerList.objectAt(i) as PlayerEntry;
            if (e && !e.isMultiplexer && e.identity && !names.includes(e.identity))
                names.push(e.identity);
        }
        return names;
    }

    readonly property bool customSelection: ignoreBrowsers || ignoredNames.length > 0
                                            || preferredName !== "" || lockedName !== ""

    property string lockedName: ""
    property bool noPlayerSelected: false
    property int candidateCount: 0
    readonly property bool canSwitch: candidateCount > 1
    readonly property bool autoPlayer: lockedName === ""

    component PlayerEntry: QtObject {
        required property bool isMultiplexer
        required property string identity
        required property var desktopEntry
        required property int playbackStatus
    }

    Instantiator {
        id: playerList
        model: mpris
        delegate: PlayerEntry {
            onPlaybackStatusChanged: source.updateSelection()
        }
        onObjectAdded: source.updateSelection()
        onObjectRemoved: source.updateSelection()
    }
    onCustomSelectionChanged: updateSelection()
    onIgnoredNamesChanged: updateSelection()
    onPreferredNameChanged: updateSelection()
    onIgnoreBrowsersChanged: updateSelection()
    // the model doesn't report every player state change
    Timer {
        interval: 2000
        repeat: true
        running: source.customSelection
        onTriggered: source.updateSelection()
    }

    function nameMatches(entry, name) {
        const id = String(entry.identity || "").toLowerCase();
        const de = String(entry.desktopEntry || "").toLowerCase();
        return id === name || de === name || (name.length >= 3 && (id.includes(name) || de.includes(name)));
    }
    function isBrowser(entry) {
        const t = (String(entry.identity || "") + " " + String(entry.desktopEntry || "")).toLowerCase();
        return /firefox|chrom|brave|vivaldi|opera|msedge|microsoft edge|epiphany|falkon|librewolf|floorp|waterfox|\bzen\b|plasma-browser-integration/.test(t);
    }
    function isIgnored(entry) {
        return (ignoreBrowsers && isBrowser(entry)) || ignoredNames.some(n => nameMatches(entry, n));
    }
    function candidates() {
        const out = [];
        for (let i = 0; i < playerList.count; i++) {
            const e = playerList.objectAt(i) as PlayerEntry;
            if (e && !e.isMultiplexer && !isIgnored(e))
                out.push({ row: i, identity: e.identity, entry: e,
                           playing: e.playbackStatus === Mpris.PlaybackStatus.Playing });
        }
        return out;
    }
    function chooseCandidate(cands) {
        if (lockedName !== "") {
            const locked = cands.find(c => c.identity === lockedName);
            if (locked)
                return locked;
        }
        const preferred = preferredName ? cands.find(c => nameMatches(c.entry, preferredName)) : null;
        if (preferred && preferred.playing)
            return preferred;
        const playing = cands.find(c => c.playing);
        if (playing)
            return playing;
        if (preferred)
            return preferred;
        for (let i = 0; i < playerList.count; i++) {
            const e = playerList.objectAt(i) as PlayerEntry;
            if (e && e.isMultiplexer) {
                const recent = cands.find(c => c.identity === e.identity);
                if (recent)
                    return recent;
            }
        }
        return cands.length ? cands[0] : null;
    }
    function updateSelection() {
        const cands = candidates();
        candidateCount = cands.length;
        if (lockedName !== "" && !cands.some(c => c.identity === lockedName))
            lockedName = "";
        let row = -1;
        if (!customSelection) {
            for (let i = 0; i < playerList.count; i++) {
                const e = playerList.objectAt(i) as PlayerEntry;
                if (e && e.isMultiplexer) { row = i; break; }
            }
            noPlayerSelected = false;
        } else {
            const chosen = chooseCandidate(cands);
            noPlayerSelected = !chosen;
            row = chosen ? chosen.row : -1;
        }
        if (row >= 0 && mpris.currentIndex !== row)
            mpris.currentIndex = row;
    }
    function nextPlayer() {
        const names = [""].concat(candidates().map(c => c.identity));
        lockedName = names[(names.indexOf(lockedName) + 1) % names.length];
        updateSelection();
    }

    function updatePosition() { if (player) player.updatePosition(); }
    function togglePlay() { if (canControl) player.PlayPause(); }
    function next() { if (canGoNext) player.Next(); }
    function previous() { if (canGoPrevious) player.Previous(); }
    function seekTo(fraction) {
        if (!canSeek)
            return;
        player.position = Math.max(0, Math.min(1, fraction)) * lengthUs;
        positionRefresh.restart();
    }
    Timer {
        id: positionRefresh
        interval: 250
        onTriggered: source.updatePosition()
    }
    function toggleShuffle() {
        if (canShuffle)
            player.shuffle = shuffleOn ? Mpris.ShuffleStatus.Off : Mpris.ShuffleStatus.On;
    }
    function cycleLoop() {
        if (!canLoop)
            return;
        player.loopStatus = loopMode === "none" ? Mpris.LoopStatus.Playlist
                          : loopMode === "playlist" ? Mpris.LoopStatus.Track
                          : Mpris.LoopStatus.None;
    }
    function setVolume(fraction) {
        if (hasVolume)
            player.volume = Math.max(0, Math.min(1, fraction));
    }
    function changeVolume(up) {
        if (canControl)
            player.changeVolume(up ? 0.05 : -0.05, true);
    }
    function raise() { if (canRaise) player.Raise(); }
}
