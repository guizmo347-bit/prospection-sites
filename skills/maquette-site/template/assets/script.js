// Menu mobile
const toggle = document.querySelector('.menu-toggle');
const links = document.querySelector('.nav-links');
if (toggle) toggle.addEventListener('click', () => {
  const open = links.classList.toggle('open');
  toggle.setAttribute('aria-expanded', open);
});

// Apparition douce au défilement
const io = new IntersectionObserver((entries) => entries.forEach((e) => {
  if (e.isIntersecting) { e.target.classList.add('visible'); io.unobserve(e.target); }
}), { threshold: 0.12 });
document.querySelectorAll('.reveal').forEach((el) => io.observe(el));

// Surligne le jour courant dans le tableau des horaires (data-day: 1 = lundi … 7 = dimanche)
const today = ((new Date().getDay() + 6) % 7) + 1;
document.querySelectorAll(`.hours tr[data-day="${today}"]`).forEach((tr) => tr.classList.add('today'));

// Galerie : agrandissement au clic
const box = document.querySelector('.lightbox');
if (box) {
  document.querySelectorAll('.gallery .ph img').forEach((img) => img.parentElement.addEventListener('click', () => {
    box.querySelector('img').src = img.src; box.classList.add('open');
  }));
  box.addEventListener('click', () => box.classList.remove('open'));
}

// Année du pied de page
document.querySelectorAll('.year').forEach((el) => (el.textContent = new Date().getFullYear()));
