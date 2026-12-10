// toast('Текст') — сообщение снизу. Кнопки с data-toast="Текст" показывают его сами.
function toast(text) {
  document.querySelectorAll('.toast').forEach((t) => t.remove());
  const t = document.createElement('div');
  t.className = 'toast';
  t.textContent = text;
  document.body.append(t);
  setTimeout(() => t.remove(), 2000);
}
document.addEventListener('click', (e) => {
  const b = e.target.closest('[data-toast]');
  if (b) toast(b.dataset.toast);
});
