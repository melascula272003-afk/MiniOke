# MiniOke QA checklist

Use this for manual verification on a real device (Android is the primary
target; iOS needs macOS). Automated coverage lives in `test/`.

## Singing screen

- [ ] Countdown 3-2-1 appears, then the song starts.
- [ ] Lyrics highlight the active line and scroll smoothly.
- [ ] With word-timed LRC, the current word is highlighted.
- [ ] Lyric offset +/- moves the highlight earlier/later; 0 restores sync.
- [ ] Font-size slider changes the lyric size without layout overflow.
- [ ] Key -/+ changes the pitch guide and target note display.
- [ ] Tempo slider changes playback speed (0.7x-1.3x) without crashing.
- [ ] Mic permission prompt appears; denying continues in practice mode.
- [ ] Finish & Score shows the results page and saves local history.
- [ ] Leaving mid-song stops the mic and the player.

## Data & offline

- [ ] First launch after upgrade imports old favorites, history and custom songs.
- [ ] Running the app twice does not duplicate imported history.
- [ ] Airplane mode: the built-in catalog opens, favorites/history work.
- [ ] Catalog sync with a configured backend does not block the first frame.

## Audio (device required)

- [ ] Pitch meter responds to a sustained note and is stable on silence.
- [ ] Latency offset (-250..250 ms) changes scoring, not lyric display.
- [ ] Bluetooth headset routes mic and playback correctly.
- [ ] No feedback/howling with headphones; warning shown when using speaker.

## Content

- [ ] A track without license metadata never appears in the catalog.
- [ ] Credits show attribution for every CC track.
- [ ] User-imported files stay private to the device/user.
