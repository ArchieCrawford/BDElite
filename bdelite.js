// Old #tryouts bookmarks should land on Upcoming Events.
function landOnEventsFromOldHash() {
  if (location.hash === '#tryouts') {
    history.replaceState(null, '', '#events');
    document.getElementById('events')?.scrollIntoView();
  }
}
landOnEventsFromOldHash();
window.addEventListener('hashchange', landOnEventsFromOldHash);

// Mobile nav toggle
const navToggle = document.getElementById('navToggle');
const navLinks = document.getElementById('navLinks');

if (navToggle && navLinks) {
  navToggle.addEventListener('click', () => {
    const open = navLinks.classList.toggle('open');
    navToggle.setAttribute('aria-expanded', String(open));
  });
  navLinks.addEventListener('click', (e) => {
    if (e.target.tagName === 'A') {
      navLinks.classList.remove('open');
      navToggle.setAttribute('aria-expanded', 'false');
    }
  });
}
