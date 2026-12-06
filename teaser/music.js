// The teaser's music: "Turn This Up a Little Louder!" by Michael Ramir C., from Mixkit, under the Mixkit Stock Music
// Free License. `swift teaser/assets.swift` downloads it; it isn't committed. The page renders it offline, so the
// preview and the export play the same sound, and the page's sync points cut it: a downbeat lands on the pop, it
// stops when Now Playing pauses, and on play it picks up a little before where it stopped (Back a Beat).
"use strict";

// Its own scope, so its names don't meet the page's. The page uses music(), renderMusic() and wavBase64().
(() => {
const sampleRate = 48000;
// `downbeat` is the time in the file where the band comes in after a 4-beat intro; it lands on the pop. The track is
// 120 BPM. `back` is how far it steps back on play: two beats, so with the 1-second pause it stays on its bar lines.
// `level` is its gain, and `click` the gain of the click on the pause and the play.
const track = { url: "assets/music.mp3", downbeat: 2.005, back: 1, level: 0.8, click: 0.5 };

let sync = null;
/** The page's sync points: `pop`, and `stop` and `resume` for Now Playing's pause and play. */
function music(points) { sync = points; }

/** Decodes the music file, or returns null when it isn't there. */
async function loadTrack(url) {
  const response = await fetch(url).catch(() => null);
  if (!response?.ok) {
    console.log(`music.js: no ${url}; run swift teaser/assets.swift. The music is silent.`);
    return null;
  }
  return new OfflineAudioContext({ numberOfChannels: 2, length: 1, sampleRate }).decodeAudioData(await response.arrayBuffer());
}

/** Plays `buffer` from `from` seconds into it, between `start` and `end` on the teaser, with short fades at the cuts. */
function segment(ac, out, buffer, from, start, end) {
  const source = new AudioBufferSourceNode(ac, { buffer });
  const edge = new GainNode(ac, { gain: 0 });
  edge.gain.setValueAtTime(0, start);
  edge.gain.linearRampToValueAtTime(1, start + 0.02);
  edge.gain.setValueAtTime(1, end - 0.03);
  edge.gain.linearRampToValueAtTime(0, end);
  source.connect(edge).connect(out);
  source.start(start, from);
  source.stop(end);
}

/** A short, bright button click, made from two decaying sines, so it is the same in every render. */
function clickSound(ac) {
  const length = Math.round(0.03 * sampleRate), buffer = new AudioBuffer({ numberOfChannels: 1, length, sampleRate });
  buffer.getChannelData(0).forEach((_, i, data) => {
    const t = i / sampleRate;
    data[i] = (0.65 * Math.sin(2 * Math.PI * 3200 * t) + 0.35 * Math.sin(2 * Math.PI * 1100 * t)) * Math.exp(-t / 0.004) * Math.min(1, t / 0.0005);
  });
  return buffer;
}

/** Adds two nodes into a new one. Two inputs add the same in any order; three or more don't, so mixes go in pairs. */
function sum(ac, a, b) {
  const node = new GainNode(ac);
  a.connect(node);
  b.connect(node);
  return node;
}

/** Renders the teaser's music into a stereo buffer `duration` seconds long, fading out over the last 2 seconds. */
async function renderMusic(duration, options = {}) {
  const { url, downbeat, back, level, click } = { ...track, ...options };
  const ac = new OfflineAudioContext({ numberOfChannels: 2, length: Math.ceil(duration * sampleRate), sampleRate });
  const buffer = await loadTrack(url);
  if (buffer) {
    const fade = new GainNode(ac, { gain: level });
    fade.gain.setValueAtTime(level, duration - 2);
    fade.gain.linearRampToValueAtTime(0, duration);
    const offset = downbeat - sync.pop;
    segment(ac, fade, buffer, offset, 0, sync.stop);
    segment(ac, fade, buffer, offset + sync.stop - back, sync.resume, duration);
    const clicks = [sync.stop, sync.resume].map((when) => {
      const source = new AudioBufferSourceNode(ac, { buffer: clickSound(ac) });
      source.start(when);
      return source.connect(new GainNode(ac, { gain: click }));
    });
    sum(ac, sum(ac, fade, clicks[0]), clicks[1]).connect(ac.destination);
  }
  return ac.startRendering();
}

/** Encodes a buffer as a 16-bit stereo WAV file, returned in base64. */
function wavBase64(buffer) {
  const frames = buffer.length, bytes = new DataView(new ArrayBuffer(44 + frames * 4));
  const ascii = (offset, s) => [...s].forEach((c, i) => bytes.setUint8(offset + i, c.charCodeAt(0)));
  ascii(0, "RIFF"); bytes.setUint32(4, 36 + frames * 4, true); ascii(8, "WAVE");
  ascii(12, "fmt "); bytes.setUint32(16, 16, true); bytes.setUint16(20, 1, true); bytes.setUint16(22, 2, true);
  bytes.setUint32(24, sampleRate, true); bytes.setUint32(28, sampleRate * 4, true); bytes.setUint16(32, 4, true); bytes.setUint16(34, 16, true);
  ascii(36, "data"); bytes.setUint32(40, frames * 4, true);
  const sample = (x) => Math.round(Math.min(1, Math.max(-1, x)) * 32767);
  const [left, right] = [buffer.getChannelData(0), buffer.getChannelData(1)];
  for (let i = 0; i < frames; i++) {
    bytes.setInt16(44 + i * 4, sample(left[i]), true);
    bytes.setInt16(46 + i * 4, sample(right[i]), true);
  }
  let binary = "";
  const raw = new Uint8Array(bytes.buffer);
  for (let i = 0; i < raw.length; i += 0x8000) binary += String.fromCharCode.apply(null, raw.subarray(i, i + 0x8000));
  return btoa(binary);
}

Object.assign(window, { music, renderMusic, wavBase64 });
})();
