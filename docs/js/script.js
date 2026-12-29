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

// ===== The cube (home page and page not found) =====
// Three plates in a real 3D space, drawn again at each moment. With everything at rest they are exactly the drawing in the HTML.
//   - when the page opens, the plates come in spinning and fit together
//   - the mouse, or a finger dragging it, turns it a little, and it goes back by itself
//   - a click or a tap makes it come apart, spin once and fit together again
//   - scrolling the page takes it apart little by little
const calm = matchMedia('(prefers-reduced-motion: reduce)');
const cube = document.querySelector('.cube');

if (cube) {
  const slots = cube.querySelectorAll('path');
  const tilt = Math.asin(84 / 147); // how much the logo is seen from above
  const radius = 147;
  const upright = 1 / Math.cos(tilt); // from a height in the drawing to a height in the box
  const away = Number(cube.dataset.apart || 0); // the page not found shows it apart

  // Corners of each plate: [corner of the box, in quarters of a turn, and distance from the top edge]. Left is 0, front 1, right 2.
  // "out" is the way the plate goes when the cube comes apart: [x, z, up]
  const gap = 10.5 / 147;
  const half = Math.SQRT1_2;
  const plates = [
    { corners: [[0, 24], [1 - gap, 24], [1 - gap, 238], [0, 238]], out: [-half, half, -.25], light: 1, side: .35 },
    { corners: [[2, 24], [2, 114], [1 + gap, 114], [1 + gap, 24]], out: [half, half, -.25], light: 1, side: -.45 },
    { corners: [[3, 0], [2, 0], [1, 0], [0, 0]], out: [0, 0, 1], light: 1, side: 0 },
  ];
  const box = [[-1, 0], [0, 1], [1, 0], [0, -1]];
  for (const [i, plate] of plates.entries()) {
    plate.fill = slots[i].getAttribute('fill');
    plate.points = plate.corners.map(([place, down]) => {
      const [x1, z1] = box[Math.floor(place)];
      const [x2, z2] = box[Math.ceil(place)];
      const part = place % 1;
      return [radius * (x1 + (x2 - x1) * part), radius * (z1 + (z2 - z1) * part), (119 - down) * upright];
    });
    plate.grays = [...cube.querySelectorAll(plate.fill.slice(4, -1) + ' stop')].map((stop) => {
      const hex = stop.getAttribute('stop-color').slice(1);
      return { stop, value: parseInt(hex.length === 3 ? hex[0] + hex[0] : hex.slice(0, 2), 16) };
    });
  }

  const turn = { now: 0, speed: 0, target: 0 }; // to the sides
  const lean = { now: 0, speed: 0, target: 0 }; // up and down
  const scroll = { now: 0, speed: 0, target: 0 }; // 0 at the top of the page, 1 when the cube has left the screen
  const springs = [turn, lean, scroll];
  let opening = 0; // when the plates started to come in, 0 if they are not coming
  let spinning = 0; // when the spin of the click started
  let way = 1; // side of that spin
  let frame = 0;
  let last = 0;
  let finger = null;

  const settle = (part) => 1 - (1 - part) ** 4;
  const inOut = (part) => (part < .5 ? 4 * part ** 3 : 1 - (2 - 2 * part) ** 3 / 2);

  // angle: to the sides. up: up and down. apart: how far each plate is. shown: how much each one can be seen
  function draw(angle, up, apart, shown) {
    const sin = Math.sin(angle);
    const cos = Math.cos(angle);
    const above = Math.sin(tilt + up);
    const front = Math.cos(tilt + up);

    const drawn = plates.map((plate, i) => {
      let depth = 0;
      const points = plate.points.map(([px, pz, ph]) => {
        const x = px + plate.out[0] * apart[i];
        const z = pz + plate.out[1] * apart[i];
        const height = ph + plate.out[2] * apart[i];
        const near = z * cos - x * sin;
        depth += near * front + height * above;
        return [256 + x * cos + z * sin, 259 + near * above - height * front];
      });
      // Seen from behind, the corners go around the other way, and the plate is darker
      const [[ax, ay], [bx, by], [cx, cy]] = points;
      const area = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax);
      if (plate.facing === undefined) plate.facing = Math.sign(area);
      const back = Math.sign(area) !== plate.facing;
      for (const { stop, value } of plate.grays) {
        const gray = Math.min(255, Math.round(value * (1 + plate.side * sin) * (back ? .45 : 1)));
        stop.setAttribute('stop-color', `rgb(${gray}, ${gray}, ${gray})`);
      }
      return { points, depth, fill: plate.fill, shown: shown[i] };
    });

    // The furthest plate is drawn first
    drawn.sort((a, b) => a.depth - b.depth).forEach(({ points, fill, shown: opacity }, i) => {
      slots[i].setAttribute('d', 'M' + points.map(([x, y]) => x.toFixed(2) + ' ' + y.toFixed(2)).join('L') + 'z');
      slots[i].setAttribute('fill', fill);
      slots[i].setAttribute('opacity', opacity);
    });
  }

  // A soft spring. The small fixed steps make it equal on 60 and 120 Hz screens
  function move(time) {
    for (; time > 0; time -= 4) {
      const seconds = Math.min(4, time) / 1000;
      for (const spring of springs) {
        spring.speed += ((spring.target - spring.now) * 90 - spring.speed * 15) * seconds;
        spring.now += spring.speed * seconds;
      }
    }
  }

  function step(now) {
    move(Math.min(50, now - last));
    last = now;
    const resting = springs.every((s) => Math.abs(s.target - s.now) < .0005 && Math.abs(s.speed) < .0005);
    if (resting) for (const spring of springs) Object.assign(spring, { now: spring.target, speed: 0 });

    let angle = turn.now + scroll.now * 1.1;
    let up = lean.now + scroll.now * .25;
    const apart = plates.map(() => away + scroll.now * 130);
    const shown = [1, 1, 1];

    if (opening) {
      const time = (now - opening) / 1000;
      angle -= (1 - settle(Math.min(1, time / 1.9))) * Math.PI * 2.5;
      up += (1 - settle(Math.min(1, time / 1.7))) * .5;
      plates.forEach((_, i) => {
        const part = Math.min(1, Math.max(0, (time - i * .14) / 1.5));
        apart[i] += (1 - settle(part)) * 420;
        shown[i] = Math.min(1, part * 5);
      });
      if (time > 1.9) opening = 0;
    }
    if (spinning) {
      const part = Math.min(1, (now - spinning) / 1300);
      angle += inOut(part) * Math.PI * 2 * way;
      plates.forEach((_, i) => { apart[i] += Math.sin(Math.PI * part) ** 2 * 95; });
      if (part === 1) spinning = 0;
    }

    draw(angle, up, apart, shown);
    frame = resting && !opening && !spinning ? 0 : requestAnimationFrame(step);
  }

  function wake() {
    if (frame) return;
    last = performance.now();
    frame = requestAnimationFrame(step);
  }

  // The further it goes, the heavier it gets: never past 32 degrees to the sides and 14 up or down
  function aim(x, y) {
    turn.target = calm.matches ? 0 : .56 * Math.tanh(x);
    lean.target = calm.matches ? 0 : .24 * Math.tanh(y);
    wake();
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

  // Click or tap: it spins to the side that was touched
  cube.addEventListener('click', (event) => {
    if (calm.matches || spinning || opening) return;
    const area = cube.getBoundingClientRect();
    way = event.clientX < area.left + area.width / 2 ? -1 : 1;
    spinning = performance.now();
    wake();
  });

  function follow() {
    const bottom = cube.getBoundingClientRect().bottom + scrollY;
    const target = calm.matches ? 0 : Math.min(1, Math.max(0, scrollY / bottom));
    if (target === scroll.target) return;
    scroll.target = target;
    wake();
  }
  addEventListener('scroll', follow, { passive: true });
  calm.addEventListener('change', () => {
    opening = spinning = 0;
    follow();
    aim(0, 0);
  });

  // Coming from another page of the site, the logo of the header turns into the cube (see the CSS): the plates do not come in
  const [visit] = performance.getEntriesByType('navigation');
  const inside = visit?.type !== 'reload' && document.referrer.startsWith(location.origin) && 'onpagereveal' in window;
  if (!calm.matches && !inside && scrollY < 50) opening = performance.now();
  draw(0, 0, plates.map(() => away), opening ? [0, 0, 0] : [1, 1, 1]);
  cube.classList.add('ready');
  follow();
  if (opening) wake();

  // The name comes in letter by letter. Afterwards the plain text goes back
  const name = document.querySelector('.home h1');
  if (opening && name) {
    const text = name.textContent;
    name.setAttribute('aria-label', text);
    name.classList.add('letters');
    name.replaceChildren(...[...text].map((letter, i) => {
      const span = document.createElement('span');
      span.textContent = letter;
      span.ariaHidden = 'true';
      span.style.setProperty('--letter', i);
      return span;
    }));
    name.lastChild.addEventListener('animationend', () => {
      name.textContent = text;
      name.removeAttribute('aria-label');
    }, { once: true });
  }
}

// ===== From one page to the next =====
// The CSS says what flies: the cube, the title and the icons (their names are in the HTML). What is off the screen does not fly
addEventListener('pageswap', (event) => {
  if (!event.viewTransition) return;
  for (const item of document.querySelectorAll('h1, .cube, .header, .brand img')) {
    const { top, bottom } = item.getBoundingClientRect();
    if (bottom < 0 || top > innerHeight) item.style.viewTransitionName = 'none';
  }
});

// Back to this page with the back button: the names return to what the CSS says
addEventListener('pageshow', () => {
  for (const item of document.querySelectorAll('h1, .cube, .header, .brand img')) item.style.viewTransitionName = '';
});

// The lines of the lists do not come in one by one when their icons arrive flying
if (document.referrer.startsWith(location.origin) && 'onpagereveal' in window && !calm.matches) {
  document.documentElement.classList.add('arrived');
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

  // At 100% the PC restarts: the window goes off like an old screen and comes back empty. The movement is in the CSS
  const screen = setupWindow.querySelector('svg');
  screen.addEventListener('animationend', () => screen.classList.remove('restart'));

  function advance() {
    if (current === 100 && !calm.matches) {
      screen.classList.add('restart');
      wait(750, () => {
        drawn = 0;
        goTo(0, false);
        wait(1800);
      });
      return;
    }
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
    video.scrollIntoView({ behavior: calm.matches ? 'auto' : 'smooth', block: 'center' });
  });
}
