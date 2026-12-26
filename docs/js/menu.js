// ===== Side menu =====
// The browser itself opens and closes it (popovertarget, in the HTML). Only the details are here.
const menu = document.getElementById('menu');

if (menu.showPopover) {
  const header = document.querySelector('.header');
  const button = document.querySelector('.btn-menu');
  const isOpen = () => menu.matches(':popover-open');

  // Keeps the menu right below the header, also when the page is a little scrolled
  const place = () => {
    menu.style.setProperty('--menu-top', `${Math.max(0, header.getBoundingClientRect().bottom + 14)}px`);
  };

  menu.addEventListener('beforetoggle', (e) => {
    if (e.newState === 'open') place();
  });
  addEventListener('scroll', () => {
    if (isOpen()) place();
  }, { passive: true });

  // On the keyboard: past the last item, the menu closes
  menu.addEventListener('focusout', ({ relatedTarget: movedTo }) => {
    if (movedTo && movedTo !== button && !menu.contains(movedTo)) menu.hidePopover();
  });

  // Went to another page: the menu stays closed for when the person comes back
  addEventListener('pagehide', () => {
    menu.style.transition = 'none';
    if (isOpen()) menu.hidePopover();
  });
  addEventListener('pageshow', () => {
    menu.style.transition = '';
  });
}
