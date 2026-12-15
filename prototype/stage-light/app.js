/* MiniOke · Stage Light prototype interactions.
   Plain JS, no dependencies. Keyboard operable, reduced-motion aware. */

(() => {
  'use strict';

  const $ = (selector, root = document) => root.querySelector(selector);
  const $$ = (selector, root = document) => [...root.querySelectorAll(selector)];

  const screens = ['discover', 'library', 'sing', 'results', 'rank', 'profile', 'system'];
  const tabForScreen = {
    discover: 'discover',
    library: 'library',
    sing: 'discover',
    results: 'discover',
    rank: 'rank',
    profile: 'profile',
    system: 'profile',
  };

  const themeToggle = $('#themeToggle');
  const reduceMotion = $('#reduceMotion');
  const sheet = $('#sheet');
  const sheetScrim = $('#sheetScrim');
  const dialogEl = $('#dialog');
  const dialogScrim = $('#dialogScrim');
  const toastEl = $('#toast');
  const songProgress = $('#songProgress');
  const progressFill = $('#progressFill');
  const songTime = $('#songTime');
  const pitchMeter = $('#pitchMeter');
  const pitchReadout = $('#pitchReadout');
  const targetNote = $('#targetNote');
  const keyLabel = $('#keyLabel');
  const keyDown = $('#keyDown');
  const keyUp = $('#keyUp');
  const micBtn = $('#micBtn');

  const SONG_DURATION = 184; // 3:04
  let elapsed = 42;
  let songTimer = null;
  let pitchTimer = null;
  let pitchPos = 50;
  let transpose = 0;
  let toastTimer = null;
  let focusBeforeSheet = null;
  let focusBeforeDialog = null;

  const NOTE_NAMES = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'];
  const noteName = (midi) => `${NOTE_NAMES[midi % 12]}${Math.floor(midi / 12) - 1}`;
  const formatTime = (totalSeconds) => {
    const minutes = Math.floor(totalSeconds / 60);
    const seconds = Math.floor(totalSeconds % 60);
    return `${minutes}:${String(seconds).padStart(2, '0')}`;
  };

  // ---------------------------------------------------------------- storage
  const readStore = (key) => {
    try {
      return localStorage.getItem(key);
    } catch {
      return null;
    }
  };
  const writeStore = (key, value) => {
    try {
      localStorage.setItem(key, value);
    } catch {
      /* private mode - prototype keeps working */
    }
  };

  // ------------------------------------------------------------------ theme
  const applyTheme = (theme) => {
    const isDark = theme !== 'light';
    document.documentElement.dataset.theme = isDark ? 'dark' : 'light';
    if (themeToggle) {
      themeToggle.setAttribute('aria-pressed', String(!isDark));
      themeToggle.setAttribute('aria-label', isDark ? 'Switch to light mode' : 'Switch to dark mode');
      const use = $('use', themeToggle);
      if (use) use.setAttribute('href', isDark ? '#i-sun' : '#i-moon');
    }
    $$('[data-theme-toggle]').forEach((button) => {
      const use = $('use', button);
      if (use) use.setAttribute('href', isDark ? '#i-moon' : '#i-sun');
      button.setAttribute('aria-label', isDark ? 'Switch to light mode' : 'Switch to dark mode');
    });
    $$('[data-theme-set]').forEach((button) => {
      const selected = button.dataset.themeSet === (isDark ? 'dark' : 'light');
      button.classList.toggle('is-selected', selected);
      button.setAttribute('aria-pressed', String(selected));
    });
  };
  applyTheme(readStore('stage-light-theme') || 'dark');

  const flipTheme = () => {
    const next = document.documentElement.dataset.theme === 'dark' ? 'light' : 'dark';
    applyTheme(next);
    writeStore('stage-light-theme', next);
  };
  themeToggle?.addEventListener('click', flipTheme);
  $$('[data-theme-toggle]').forEach((button) => button.addEventListener('click', flipTheme));
  $$('[data-theme-set]').forEach((button) => {
    button.addEventListener('click', () => {
      applyTheme(button.dataset.themeSet);
      writeStore('stage-light-theme', button.dataset.themeSet);
    });
  });

  // --------------------------------------------------------- reduced motion
  const storedMotion = readStore('stage-light-motion');
  const prefersReduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  const setReducedMotion = (value) => {
    document.documentElement.dataset.reducedMotion = String(value);
    if (reduceMotion) reduceMotion.checked = value;
  };
  setReducedMotion(storedMotion !== null ? storedMotion === 'true' : prefersReduced);
  reduceMotion?.addEventListener('change', () => {
    setReducedMotion(reduceMotion.checked);
    writeStore('stage-light-motion', String(reduceMotion.checked));
  });

  // ------------------------------------------------------------- navigation
  const stopStage = () => {
    clearInterval(songTimer);
    clearInterval(pitchTimer);
    songTimer = null;
    pitchTimer = null;
  };

  const updateSongUi = () => {
    const percent = Math.round((elapsed / SONG_DURATION) * 100);
    progressFill.style.width = `${percent}%`;
    songProgress.setAttribute('aria-valuenow', String(percent));
    songTime.textContent = `${formatTime(elapsed)} / ${formatTime(SONG_DURATION)}`;
  };

  const updatePitch = () => {
    pitchPos = Math.max(18, Math.min(82, pitchPos + (Math.random() * 16 - 8)));
    pitchMeter.style.setProperty('--pos', pitchPos.toFixed(1));
    const cents = Math.round((pitchPos - 50) * 4);
    const note = noteName(60 + transpose);
    pitchReadout.textContent = `${cents >= 0 ? '+' : ''}${cents} cents · ${note}`;
    pitchMeter.setAttribute(
      'aria-label',
      `Pitch meter: ${Math.abs(cents)} cents ${cents >= 0 ? 'sharp' : 'flat'}, target ${note}`,
    );
  };

  const startStage = () => {
    stopStage();
    elapsed = 42;
    pitchPos = 50;
    updateSongUi();
    updatePitch();
    songTimer = setInterval(() => {
      elapsed = Math.min(SONG_DURATION, elapsed + 1);
      updateSongUi();
      if (elapsed >= SONG_DURATION) stopStage();
    }, 1000);
    pitchTimer = setInterval(updatePitch, 700);
  };

  const showScreen = (name, { focus = true } = {}) => {
    const target = document.getElementById(`screen-${name}`);
    if (!target || !screens.includes(name)) return;
    $$('.screen').forEach((screen) => {
      const active = screen === target;
      screen.hidden = !active;
      screen.classList.toggle('is-active', active);
    });
    document.body.dataset.active = name;

    const activeTab = tabForScreen[name];
    $$('.tab').forEach((tab) => {
      const active = tab.dataset.target === activeTab;
      tab.classList.toggle('is-active', active);
      if (active) tab.setAttribute('aria-current', 'page');
      else tab.removeAttribute('aria-current');
    });

    stopStage();
    if (name === 'sing') startStage();

    window.scrollTo(0, 0);
    if (focus) {
      requestAnimationFrame(() => {
        const heading = $('h1[tabindex="-1"]', target);
        heading?.focus({ preventScroll: true });
      });
    }
  };

  $$('.tab[data-target]').forEach((tab) =>
    tab.addEventListener('click', () => showScreen(tab.dataset.target)),
  );
  document.addEventListener('click', (event) => {
    const link = event.target.closest('[data-goto]');
    if (!link) return;
    event.preventDefault();
    showScreen(link.dataset.goto);
  });

  document.body.dataset.active = 'discover';

  // --------------------------------------------------- favorites and chips
  document.addEventListener('click', (event) => {
    const heart = event.target.closest('.heart');
    if (!heart) return;
    const pressed = heart.getAttribute('aria-pressed') === 'true';
    heart.setAttribute('aria-pressed', String(!pressed));
    const use = $('use', heart);
    if (use) use.setAttribute('href', pressed ? '#i-heart' : '#i-heart-fill');
  });

  $$('.chips').forEach((group) => {
    group.addEventListener('click', (event) => {
      const chip = event.target.closest('.chip');
      if (!chip || chip.disabled) return;
      $$('.chip', group).forEach((item) => {
        const selected = item === chip;
        item.classList.toggle('chip--selected', selected);
        item.setAttribute('aria-pressed', String(selected));
      });
    });
  });

  // ------------------------------------------------------------ rank scopes
  $$('[data-scope]').forEach((button) => {
    button.addEventListener('click', () => {
      $$('[data-scope]').forEach((item) => {
        const selected = item === button;
        item.classList.toggle('is-selected', selected);
        item.setAttribute('aria-pressed', String(selected));
      });
      const friends = button.dataset.scope === 'friends';
      $('#friendsEmpty').hidden = !friends;
      $('#leaderboard').hidden = friends;
    });
  });

  // --------------------------------------------------------------- overlays
  const trapFocus = (container, event) => {
    if (event.key !== 'Tab') return;
    const focusable = $$(
      'button:not([disabled]), [href], input:not([disabled]), select, textarea, [tabindex]:not([tabindex="-1"])',
      container,
    ).filter((element) => element.offsetParent !== null);
    if (focusable.length === 0) return;
    const first = focusable[0];
    const last = focusable[focusable.length - 1];
    if (event.shiftKey && document.activeElement === first) {
      event.preventDefault();
      last.focus();
    } else if (!event.shiftKey && document.activeElement === last) {
      event.preventDefault();
      first.focus();
    }
  };

  const openSheet = () => {
    focusBeforeSheet = document.activeElement;
    sheet.hidden = false;
    sheetScrim.hidden = false;
    $('input', sheet)?.focus();
  };
  const closeSheet = () => {
    if (sheet.hidden) return;
    sheet.hidden = true;
    sheetScrim.hidden = true;
    focusBeforeSheet?.focus?.();
  };
  $('#openSettings')?.addEventListener('click', openSheet);
  $('#openSheet')?.addEventListener('click', openSheet);
  $('#closeSheet')?.addEventListener('click', closeSheet);
  sheetScrim.addEventListener('click', closeSheet);

  const openDialog = () => {
    focusBeforeDialog = document.activeElement;
    dialogEl.hidden = false;
    dialogScrim.hidden = false;
    $('#dialogCancel')?.focus();
  };
  const closeDialog = () => {
    if (dialogEl.hidden) return;
    dialogEl.hidden = true;
    dialogScrim.hidden = true;
    focusBeforeDialog?.focus?.();
  };
  $('#exitSing')?.addEventListener('click', openDialog);
  $('#openDialog')?.addEventListener('click', openDialog);
  $('#dialogCancel')?.addEventListener('click', closeDialog);
  dialogScrim.addEventListener('click', closeDialog);
  $('#dialogConfirm')?.addEventListener('click', () => {
    closeDialog();
    showScreen('discover');
    showToast('Session discarded');
  });

  document.addEventListener('keydown', (event) => {
    if (event.key === 'Escape') {
      if (!sheet.hidden) closeSheet();
      else if (!dialogEl.hidden) closeDialog();
      return;
    }
    if (!sheet.hidden) trapFocus(sheet, event);
    if (!dialogEl.hidden) trapFocus(dialogEl, event);
  });

  // ----------------------------------------------------------------- toast
  const showToast = (message) => {
    toastEl.textContent = message;
    toastEl.classList.add('is-visible');
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => toastEl.classList.remove('is-visible'), 2400);
  };
  document.addEventListener('click', (event) => {
    const trigger = event.target.closest('[data-toast]');
    if (trigger) showToast(trigger.dataset.toast);
  });

  // ------------------------------------------------------- singing controls
  const updateKey = () => {
    keyLabel.textContent = transpose === 0 ? 'Key: Original' : `Key: ${transpose > 0 ? '+' : ''}${transpose} st`;
    targetNote.textContent = `Target ${noteName(60 + transpose)}`;
    keyDown.disabled = transpose <= -6;
    keyUp.disabled = transpose >= 6;
    updatePitch();
  };
  keyDown?.addEventListener('click', () => {
    transpose = Math.max(-6, transpose - 1);
    updateKey();
  });
  keyUp?.addEventListener('click', () => {
    transpose = Math.min(6, transpose + 1);
    updateKey();
  });

  micBtn?.addEventListener('click', () => {
    const on = micBtn.getAttribute('aria-pressed') === 'true';
    micBtn.setAttribute('aria-pressed', String(!on));
    micBtn.setAttribute('aria-label', on ? 'Microphone muted' : 'Microphone active');
    showToast(on ? 'Microphone muted' : 'Microphone active');
  });

  // ------------------------------------------------------------ sheet sliders
  const bindSlider = (rangeId, outputId, format) => {
    const range = document.getElementById(rangeId);
    const output = document.getElementById(outputId);
    if (!range || !output) return;
    const render = () => {
      output.textContent = format(range.value);
    };
    range.addEventListener('input', render);
    render();
  };
  bindSlider('offsetRange', 'offsetOut', (value) => `${value} ms`);
  bindSlider('sizeRange', 'sizeOut', (value) => value);
  bindSlider('tempoRange', 'tempoOut', (value) => `${Number(value).toFixed(2)}x`);

  $('#sheetReset')?.addEventListener('click', () => {
    $('#offsetRange').value = 0;
    $('#sizeRange').value = 20;
    $('#tempoRange').value = 1;
    ['offsetRange', 'sizeRange', 'tempoRange'].forEach((id) =>
      document.getElementById(id).dispatchEvent(new Event('input')),
    );
    showToast('Settings reset');
  });
})();
