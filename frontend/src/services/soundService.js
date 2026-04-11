// Web Audio API orqali ovoz yaratish

let audioCtx = null;

function getCtx() {
  if (!audioCtx) {
    audioCtx = new (window.AudioContext || window.webkitAudioContext)();
  }
  return audioCtx;
}

// --- Generators ---

function playTone(freq, duration, type = 'sine', volume = 0.4, delay = 0) {
  const ctx = getCtx();
  const osc = ctx.createOscillator();
  const gain = ctx.createGain();
  osc.connect(gain);
  gain.connect(ctx.destination);
  osc.type = type;
  osc.frequency.value = freq;
  gain.gain.setValueAtTime(0, ctx.currentTime + delay);
  gain.gain.linearRampToValueAtTime(volume, ctx.currentTime + delay + 0.01);
  gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + delay + duration);
  osc.start(ctx.currentTime + delay);
  osc.stop(ctx.currentTime + delay + duration + 0.05);
}

const generators = {
  bell: () => {
    playTone(880, 1.2, 'sine', 0.5);
    playTone(1760, 0.6, 'sine', 0.15, 0.0);
    playTone(2640, 0.3, 'sine', 0.08, 0.0);
  },
  chime: () => {
    [523, 659, 784, 1047].forEach((f, i) => playTone(f, 0.6, 'sine', 0.35, i * 0.18));
  },
  beep: () => {
    playTone(880, 0.12, 'square', 0.3);
    playTone(880, 0.12, 'square', 0.3, 0.2);
    playTone(880, 0.12, 'square', 0.3, 0.4);
  },
  alarm: () => {
    for (let i = 0; i < 6; i++) {
      playTone(i % 2 === 0 ? 880 : 660, 0.14, 'sawtooth', 0.25, i * 0.15);
    }
  },
  soft: () => {
    playTone(523, 0.5, 'sine', 0.3);
    playTone(784, 0.5, 'sine', 0.2, 0.25);
  },
  ding: () => {
    playTone(1047, 0.8, 'sine', 0.45);
    playTone(1319, 0.4, 'sine', 0.2, 0.1);
  },
  pulse: () => {
    for (let i = 0; i < 3; i++) {
      playTone(440, 0.08, 'sine', 0.4, i * 0.3);
      playTone(880, 0.08, 'sine', 0.2, i * 0.3 + 0.1);
    }
  },
  marimba: () => {
    [784, 1047, 1319, 784].forEach((f, i) => playTone(f, 0.45, 'sine', 0.4, i * 0.15));
  },
};

// Fayl audio uchun
const fileAudios = {};

export const SOUNDS = [
  { id: 'bell',    name: "Qo'ng'iroq",   icon: '🔔', type: 'generated' },
  { id: 'chime',   name: 'Jaranglash',  icon: '🎵', type: 'generated' },
  { id: 'ding',    name: 'Ding',         icon: '✨', type: 'generated' },
  { id: 'soft',    name: 'Yumshoq',      icon: '🌙', type: 'generated' },
  { id: 'beep',    name: 'Signal',       icon: '📡', type: 'generated' },
  { id: 'alarm',   name: 'Budilnik',     icon: '⏰', type: 'generated' },
  { id: 'pulse',   name: 'Puls',         icon: '💫', type: 'generated' },
  { id: 'marimba', name: 'Marimba',      icon: '🎶', type: 'generated' },
  { id: 'none',    name: 'Ovozsiz',      icon: '🔕', type: 'none' },
];

let previewAudio = null;
let previewOscStopper = null;

export function previewSound(soundId, customUrl = null) {
  stopPreview();

  if (soundId === 'none') return;

  // Custom fayl
  if (customUrl) {
    previewAudio = new Audio(customUrl);
    previewAudio.volume = 0.7;
    previewAudio.play().catch(() => {});
    previewOscStopper = setTimeout(stopPreview, 8000);
    return;
  }

  // Generated sound
  if (generators[soundId]) {
    generators[soundId]();
    previewOscStopper = setTimeout(stopPreview, 3000);
  }
}

export function stopPreview() {
  if (previewAudio) {
    previewAudio.pause();
    previewAudio.currentTime = 0;
    previewAudio = null;
  }
  if (previewOscStopper) {
    clearTimeout(previewOscStopper);
    previewOscStopper = null;
  }
}

export function playSound(soundId, customUrl = null) {
  if (soundId === 'none') return;

  if (customUrl) {
    const audio = new Audio(customUrl);
    audio.volume = 0.7;
    audio.play().catch(() => {});
    return;
  }

  if (generators[soundId]) {
    generators[soundId]();
  }
}

// Custom fayllarni localStorage'da saqlash (base64 bilan)
const CUSTOM_KEY = 'web_custom_sounds';
const MAX_FILE_SIZE = 3 * 1024 * 1024; // 3 MB

export function getCustomSounds() {
  try {
    const list = JSON.parse(localStorage.getItem(CUSTOM_KEY) || '[]');
    // base64 dan blobUrl qayta yaratish
    return list.map((s) => {
      if (s.base64 && !fileAudios[s.id]) {
        fileAudios[s.id] = s.base64;
      }
      return { ...s, blobUrl: fileAudios[s.id] || null };
    });
  } catch {
    return [];
  }
}

export function saveCustomSound(sound) {
  const list = JSON.parse(localStorage.getItem(CUSTOM_KEY) || '[]');
  list.push(sound);
  localStorage.setItem(CUSTOM_KEY, JSON.stringify(list));
}

export function removeCustomSound(id) {
  const list = JSON.parse(localStorage.getItem(CUSTOM_KEY) || '[]').filter((s) => s.id !== id);
  localStorage.setItem(CUSTOM_KEY, JSON.stringify(list));
  delete fileAudios[id];
}

export function addFileSound(file) {
  return new Promise((resolve, reject) => {
    if (file.size > MAX_FILE_SIZE) {
      reject(new Error(`Fayl juda katta (max 3 MB). Joriy: ${(file.size / 1024 / 1024).toFixed(1)} MB`));
      return;
    }
    const reader = new FileReader();
    reader.onload = (e) => {
      const base64 = e.target.result; // data:audio/...;base64,...
      const id = `custom_${Date.now()}`;
      fileAudios[id] = base64;
      const sound = {
        id,
        name: file.name.replace(/\.[^.]+$/, ''),
        icon: '🎵',
        type: 'custom',
        base64,
        blobUrl: base64,
      };
      // base64 bilan saqlash (blobUrl saqlanmaydi)
      saveCustomSound({ id: sound.id, name: sound.name, icon: sound.icon, type: sound.type, base64 });
      resolve({ ...sound });
    };
    reader.onerror = () => reject(new Error('Fayl o\'qilmadi'));
    reader.readAsDataURL(file);
  });
}
