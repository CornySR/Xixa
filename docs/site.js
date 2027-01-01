const gallery = document.querySelector('.gallery');
const slides = Array.from(gallery.querySelectorAll('figure'));
const controls = document.querySelector('.controls');
const counter = document.querySelector('#counter');
let current = 0;

function showDungeon(index) {
  current = (index + slides.length) % slides.length;
  slides.forEach((slide, i) => { slide.hidden = i !== current; });
  counter.textContent = [current + 1, slides.length].map(n => String(n).padStart(2, '0')).join(' / ');
}

document.querySelector('#prev').addEventListener('click', () => showDungeon(current - 1));
document.querySelector('#next').addEventListener('click', () => showDungeon(current + 1));
controls.addEventListener('keydown', event => {
  if (event.key === 'ArrowLeft') showDungeon(current - 1);
  if (event.key === 'ArrowRight') showDungeon(current + 1);
});
showDungeon(0);
gallery.classList.add('ready');
controls.hidden = false;

const modal = document.querySelector('#trailer');
const film = modal.querySelector('video');
document.querySelector('#watch').addEventListener('click', event => {
  if (!modal.showModal || !film.canPlayType('video/mp4')) return;
  event.preventDefault();
  modal.showModal();
  film.play().catch(() => { /* The native controls remain available. */ });
});
modal.querySelector('button').addEventListener('click', () => modal.close());
modal.addEventListener('click', event => {
  if (event.target === modal) modal.close();
});
modal.addEventListener('close', () => film.pause());
