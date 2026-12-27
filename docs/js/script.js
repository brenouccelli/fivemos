// The texts below follow the language of the page: 'pt-BR' or 'en'
const language = document.documentElement.lang;

// ===== Touch =====
// Tells the CSS where a button or a line was touched. The light and the movements are in css/style.css.
document.addEventListener('click', (event) => {
  const item = event.target.closest('a, button, summary, label');
  if (!item || event.target.matches('input')) return; // a label also sends the click of its own input
  const area = item.getBoundingClientRect();
  const byKeyboard = event.detail === 0; // there is no point: the light starts in the middle
  item.style.setProperty('--touch-x', byKeyboard ? '50%' : event.clientX - area.left + 'px');
  item.style.setProperty('--touch-y', byKeyboard ? '50%' : event.clientY - area.top + 'px');
  item.classList.remove('touched');
  item.getBoundingClientRect(); // makes the browser notice, so that a second touch also plays
  item.classList.add('touched');
});

for (const end of ['animationend', 'animationcancel']) {
  document.addEventListener(end, ({ target: item, animationName }) => {
    if (animationName === 'light') item.classList.remove('touched');
  });
}

// The iPhone only shows a button being pressed (:active) on pages that listen to touches
document.addEventListener('touchstart', () => {}, { passive: true });

// Clicked a download: the arrow of the button drops a few times
for (const button of document.querySelectorAll('#iso-link, .btn-bat')) {
  button.addEventListener('click', () => button.classList.add('downloading'));
  button.addEventListener('animationend', ({ animationName }) => {
    if (animationName === 'drop') button.classList.remove('downloading');
  });
}

// ===== Scrolling =====
// The setup window, the shortcuts and the steps that were off screen come in when they show up.
const entrance = new IntersectionObserver((entries) => {
  for (const { target: item, isIntersecting: onScreen } of entries) {
    item.toggleAttribute('data-offscreen', !onScreen);
    if (onScreen) entrance.unobserve(item);
  }
}, { rootMargin: '0px 0px 60px' });

for (const item of document.querySelectorAll('.window, .shortcut, .steps li')) entrance.observe(item);

// ===== Home page: setup window =====
// Plays the first login of Fivem OS by itself. The bar can also be dragged or moved with the arrow keys.
const setupWindow = document.querySelector('.window');

if (setupWindow) {
  // [percentage, text]. The Portuguese texts are the ones the real setup shows; the English ones are their translation
  const stages = {
    'pt-BR': [
      [0, 'Esperando a area de trabalho ficar pronta...'],
      [3, 'Desligando tarefas agendadas de telemetria...'],
      [7, 'Modo escuro e notificacoes desligadas...'],
      [10, 'Plano de energia promax...'],
      [13, 'Ajustes de FPS...'],
      [14, 'Baixando o Spotify Lite (github.com/TeamAntiLag)...'],
      [24, 'Baixando o FiveM...'],
      [27, 'Menos uso de RAM...'],
      [40, 'Baixando o Google Chrome...'],
      [44, 'Instalando o Google Chrome...'],
      [50, 'Instalando a Steam...'],
      [57, 'Instalando o Discord (fica minimizado, nao precisa mexer)...'],
      [76, 'Instalando o Rockstar Games Launcher...'],
      [84, 'Programas instalados.'],
      [99, 'Finalizando...'],
      [100, 'Pronto! O PC vai reiniciar.'],
    ],
    en: [
      [0, 'Waiting for the desktop to be ready...'],
      [3, 'Turning off scheduled telemetry tasks...'],
      [7, 'Dark mode on, notifications off...'],
      [10, 'Power plan: promax...'],
      [13, 'FPS tweaks...'],
      [14, 'Downloading Spotify Lite (github.com/TeamAntiLag)...'],
      [24, 'Downloading FiveM...'],
      [27, 'Using less RAM...'],
      [40, 'Downloading Google Chrome...'],
      [44, 'Installing Google Chrome...'],
      [50, 'Installing Steam...'],
      [57, 'Installing Discord (it stays minimized, just wait)...'],
      [76, 'Installing Rockstar Games Launcher...'],
      [84, 'Programs installed.'],
      [99, 'Finishing...'],
      [100, 'Done! The PC will restart.'],
    ],
  }[language];

  const title = document.getElementById('window-title');
  const percent = document.getElementById('window-percent');
  const text = document.getElementById('window-text');
  const cursor = document.getElementById('window-cursor');
  const touch = document.getElementById('window-touch');
  const control = document.getElementById('window-control');

  let current = 0; // stage of the window, from 0 to 100
  let drawn = 0; // number on the screen: in the middle of the animation it has not reached "current" yet
  let sentence = '';
  let timer = 0;
  let frame = 0;

  const previousStage = () => stages.findLast((s) => s[0] < current) || stages[0];
  const nextStage = () => stages.find((s) => s[0] > current) || stages.at(-1);

  function draw(number, written) {
    const whole = Math.round(number) + '%';
    const width = written.length * 6.5;
    drawn = number;
    setupWindow.style.setProperty('--amount', number / 100);
    percent.textContent = whole;
    title.textContent = 'FiveM OS - ' + whole;
    text.textContent = written;
    text.setAttribute('textLength', width);
    cursor.setAttribute('x', 132.5 + width);
  }

  // Goes to the stage. Animated: the bar slides, the number counts and the text is typed letter by letter
  function goTo(number, animated) {
    const from = drawn;
    const start = performance.now();
    const next = stages.findLast((s) => s[0] <= number)[1];
    const type = next !== sentence;

    current = number;
    sentence = next;
    control.value = number;
    control.setAttribute('aria-valuetext', number + '%: ' + sentence);
    cancelAnimationFrame(frame);

    function step(now) {
      const time = Math.max(0, now - start);
      const part = animated ? Math.min(1, time / 700) : 1;
      const letters = animated && type ? Math.floor(time / 12) : sentence.length;
      draw(from + (number - from) * (1 - (1 - part) ** 3), sentence.slice(0, letters));
      if (part < 1 || letters < sentence.length) frame = requestAnimationFrame(step);
    }
    step(start);
  }

  function advance() {
    if (current === 100) {
      drawn = 0; // reached the end: the bar goes straight back to the start
      goTo(0, true);
    } else {
      goTo(nextStage()[0], true);
    }
    wait(current === 100 ? 3500 : 1800);
  }

  function wait(time, then = advance) {
    clearTimeout(timer);
    timer = setTimeout(then, time);
  }

  // Drag with the mouse or with a finger
  function drag(event, animated) {
    const bar = touch.getBoundingClientRect();
    const part = (event.clientX - bar.left) / bar.width;
    goTo(Math.round(Math.min(1, Math.max(0, part)) * 100), animated);
  }

  touch.addEventListener('pointerdown', (event) => {
    if (event.button !== 0) return;
    touch.setPointerCapture(event.pointerId);
    clearTimeout(timer);
    drag(event, true);
  });
  touch.addEventListener('pointermove', (event) => {
    if (touch.hasPointerCapture(event.pointerId)) drag(event, false);
  });
  touch.addEventListener('lostpointercapture', () => wait(3000));

  // Arrow keys: one stage at a time
  control.addEventListener('keydown', (event) => {
    const target = {
      ArrowRight: nextStage,
      ArrowUp: nextStage,
      ArrowLeft: previousStage,
      ArrowDown: previousStage,
    }[event.key];
    if (!target) return;
    event.preventDefault();
    goTo(target()[0], true);
    wait(3000);
  });
  control.addEventListener('input', () => {
    goTo(Number(control.value), true);
    wait(3000);
  });

  // The window opens empty. When it shows up on the screen, it goes to 24%, "Downloading FiveM...", and carries on by itself
  draw(0, '');
  new IntersectionObserver((entries, observer) => {
    if (!entries.at(-1).isIntersecting) return;
    observer.disconnect();
    if (timer) return; // the person already moved the bar
    wait(600, () => {
      goTo(24, true);
      wait(2200);
    });
  }, { threshold: .5 }).observe(setupWindow);
}

// ===== Download page: checking the steps =====
// What was checked is kept in this browser (localStorage), for both languages.
const steps = document.getElementById('steps');

if (steps) {
  const boxes = [...steps.querySelectorAll('input')];
  const count = document.getElementById('steps-count');
  const bar = document.getElementById('steps-bar');
  const words = {
    'pt-BR': { of: ' de ', done: 'Concluída' },
    en: { of: ' of ', done: 'Completed' },
  }[language];

  try {
    const saved = JSON.parse(localStorage.getItem('fivemos-steps')) || [];
    for (const box of boxes) box.checked = saved.includes(box.id);
  } catch {
    // browser without localStorage: the steps work, they are just not kept
  }

  function update() {
    const checked = boxes.filter((box) => box.checked);
    const all = checked.length === boxes.length;
    count.textContent = all ? words.done : checked.length + words.of + boxes.length;
    bar.style.setProperty('--done', checked.length / boxes.length);
    steps.parentElement.classList.toggle('done', all);
    try {
      localStorage.setItem('fivemos-steps', JSON.stringify(checked.map((box) => box.id)));
    } catch {}
  }

  steps.addEventListener('change', update);
  update();
}
