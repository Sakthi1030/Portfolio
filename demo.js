const controls = document.querySelector('.controls');
const buttons = controls.querySelectorAll('button');
const panel = document.querySelector('#demo');

function compare(days) {
  const matched = days === 6;
  for (const button of buttons) {
    button.setAttribute('aria-pressed', Number(button.dataset.days) === days);
  }
  panel.classList.toggle('matched', matched);
  document.querySelector('#number').textContent = (54000 / (200 * days)).toFixed(1);
  document.querySelector('#status').textContent = matched ? '6 days verified' : '−14.3% apparent drop';
  document.querySelector('#explanation').textContent = matched
    ? 'The six complete days average 45.0 kg, the same as last week. The full week is still unknown.'
    : 'Sunday’s file is missing. Counting it as zero makes the average look lower than last week’s 45.0 kg.';
}

for (const button of buttons) {
  button.addEventListener('click', () => compare(Number(button.dataset.days)));
}
controls.hidden = false;
