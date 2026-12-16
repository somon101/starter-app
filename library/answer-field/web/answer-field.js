// Микрофон в поле ответа: нажатие включает и выключает «Слушаю…». Сам голос подключает приложение.
document.addEventListener('click', (e) => {
  const m = e.target.closest('.afield__mic');
  if (m) m.classList.toggle('on');
});
