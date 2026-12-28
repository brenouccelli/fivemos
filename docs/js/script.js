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

// ===== Home page: the cube =====
// Turns a little towards the mouse, or with a finger dragging it, and goes back to its place by itself.
// It is a real 3D box, drawn again at each angle. With both angles at zero it is exactly the drawing in the HTML.
const cube = document.querySelector('.cube');

if (cube) {
  const faces = cube.querySelectorAll('path'); // left, right, top
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  const tilt = Math.asin(84 / 147); // how much the logo is seen from above
  const radius = 147;
  const upright = 1 / Math.cos(tilt); // from a height in the drawing to a height in the box

  // Corners of each face: [corner of the box, in quarters of a turn, and distance from the top edge]. Left is 0, front 1, right 2
  const gap = 10.5 / 147;
  const shapes = [
    [[0, 24], [1 - gap, 24], [1 - gap, 238], [0, 238]],
    [[2, 24], [2, 114], [1 + gap, 114], [1 + gap, 24]],
    [[3, 0], [2, 0], [1, 0], [0, 0]],
  ];
  const corners = [[-1, 0], [0, 1], [1, 0], [0, -1]];

  // The gray of the two sides changes with the angle, as if there was a lamp in front of the cube
  const grays = ['#cube-left', '#cube-right'].map((id) => [...cube.querySelectorAll(id + ' stop')].map((stop) => (
    { stop, value: parseInt(stop.getAttribute('stop-color').slice(1, 3), 16) }
  )));

  const turn = { now: 0, speed: 0, target: 0 }; // to the sides
  const lean = { now: 0, speed: 0, target: 0 }; // up and down
  let frame = 0;
  let last = 0;
  let finger = null;

  function draw() {
    const sin = Math.sin(turn.now);
    const cos = Math.cos(turn.now);
    const above = Math.sin(tilt + lean.now);
    const front = Math.cos(tilt + lean.now);

    shapes.forEach((shape, i) => {
      const points = shape.map(([place, down]) => {
        const [x1, z1] = corners[Math.floor(place)];
        const [x2, z2] = corners[Math.ceil(place)];
        const part = place % 1;
        const x = radius * (x1 + (x2 - x1) * part);
        const z = radius * (z1 + (z2 - z1) * part);
        const height = (down - 119) * upright;
        return (256 + x * cos + z * sin).toFixed(2) + ' ' + (259 + (z * cos - x * sin) * above + height * front).toFixed(2);
      });
      faces[i].setAttribute('d', 'M' + points.join('L') + 'z');
    });

    [1 + .35 * sin, 1 - .45 * sin].forEach((light, i) => {
      for (const { stop, value } of grays[i]) {
        const gray = Math.min(255, Math.round(value * light));
        stop.setAttribute('stop-color', `rgb(${gray}, ${gray}, ${gray})`);
      }
    });
  }

  // A soft spring. The small fixed steps make it equal on 60 and 120 Hz screens
  function step(now) {
    let time = Math.min(50, now - last);
    last = now;
    for (; time > 0; time -= 4) {
      const seconds = Math.min(4, time) / 1000;
      for (const angle of [turn, lean]) {
        angle.speed += ((angle.target - angle.now) * 90 - angle.speed * 15) * seconds;
        angle.now += angle.speed * seconds;
      }
    }
    const resting = [turn, lean].every((a) => Math.abs(a.target - a.now) < .0005 && Math.abs(a.speed) < .0005);
    if (resting) for (const angle of [turn, lean]) Object.assign(angle, { now: angle.target, speed: 0 });
    draw();
    frame = resting ? 0 : requestAnimationFrame(step);
  }

  // The further it goes, the heavier it gets: never past 32 degrees to the sides and 14 up or down
  function aim(x, y) {
    turn.target = calm.matches ? 0 : .56 * Math.tanh(x);
    lean.target = calm.matches ? 0 : .24 * Math.tanh(y);
    if (frame || (turn.target === turn.now && lean.target === lean.now)) return;
    last = performance.now();
    frame = requestAnimationFrame(step);
  }

  // Mouse: anywhere on the page
  addEventListener('pointermove', (event) => {
    if (event.pointerType !== 'mouse') return;
    const area = cube.getBoundingClientRect();
    if (area.bottom < 0) return; // scrolled past the cube
    aim((event.clientX - area.left - area.width / 2) / 500, (event.clientY - area.top - area.height / 2) / 400);
  }, { passive: true });
  document.documentElement.addEventListener('pointerleave', (event) => {
    if (event.pointerType === 'mouse') aim(0, 0);
  });

  // Finger: dragging the cube to the side. Up and down still scrolls the page (touch-action, in the CSS)
  cube.addEventListener('pointerdown', (event) => {
    if (event.pointerType === 'mouse' || finger) return;
    finger = { id: event.pointerId, x: event.clientX, y: event.clientY };
    cube.setPointerCapture(event.pointerId);
  });
  cube.addEventListener('pointermove', (event) => {
    if (finger?.id !== event.pointerId) return;
    aim((event.clientX - finger.x) / 130, (event.clientY - finger.y) / 130);
  });
  for (const end of ['pointerup', 'pointercancel', 'lostpointercapture']) {
    cube.addEventListener(end, (event) => {
      if (finger?.id !== event.pointerId) return;
      finger = null;
      aim(0, 0);
    });
  }

  calm.addEventListener('change', () => aim(0, 0));
}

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

// ===== Download page: boot menu key =====
// Each brand has its keys (data-keys) and how to press them (data-how) in the HTML
const bootKeys = document.getElementById('boot-keys');

if (bootKeys) {
  const how = document.getElementById('boot-how');
  const show = (brand) => {
    bootKeys.replaceChildren(...brand.dataset.keys.split(' ').map((name) => {
      const key = document.createElement('kbd');
      key.textContent = name;
      return key;
    }));
    how.textContent = brand.dataset.how;
  };
  for (const brand of document.querySelectorAll('[name="brand"]')) {
    brand.addEventListener('change', () => show(brand));
  }
}

// ===== Download page: the video at the moment of each step =====
const video = document.getElementById('video');

for (const link of document.querySelectorAll('.see')) {
  link.addEventListener('click', (event) => {
    event.preventDefault();
    const go = () => { video.currentTime = link.dataset.second; };
    // The video is only loaded when it plays: before that there is no moment to go to
    if (video.readyState) go();
    else video.addEventListener('loadedmetadata', go, { once: true });
    video.play().catch(() => {}); // a browser that refuses leaves the video ready for the person to play
    const calm = matchMedia('(prefers-reduced-motion: reduce)').matches;
    video.scrollIntoView({ behavior: calm ? 'auto' : 'smooth', block: 'center' });
  });
}
