function escapeHTML(text) {
  const map = { '&': '&amp;', '<': '&lt;', '>': '&gt;' };
  return text.replace(/[&<>]/g, c => map[c] || c);
}

function formatAnswer(answer) {
  const safe = escapeHTML(answer);
  const paragraphs = safe.split(/\n\n+/).map(p => `<p class="mb-2">${p.replace(/\n/g, '<br>')}</p>`).join('');
  return paragraphs || safe;
}

function setInputDisabled(disabled) {
  const inputField = document.getElementById('userInput');
  const sendBtn = document.getElementById('sendBtn');
  if (inputField) inputField.disabled = disabled;
  if (sendBtn) sendBtn.disabled = disabled;
}

function sendMessage() {
  const inputField = document.getElementById('userInput');
  const chatWindow = document.getElementById('chatWindow');
  const userMessage = inputField.value.trim();

  if (!userMessage) return;

  // user bubble
  const userBubble = document.createElement('div');
  userBubble.className = 'text-right';
  userBubble.innerHTML = `<div class="inline-block bg-blue-100 text-blue-900 px-4 py-2 rounded-lg">${escapeHTML(userMessage)}</div>`;
  chatWindow.appendChild(userBubble);

  // pending bubble
  const pending = document.createElement('div');
  pending.className = 'text-left';
  pending.innerHTML = `<div class="inline-flex items-center gap-2 bg-gray-100 text-gray-700 px-4 py-2 rounded-lg">
    <span>Thinking…</span>
    <span class="inline-flex">
      <span class="w-1.5 h-1.5 bg-gray-400 rounded-full animate-pulse"></span>
      <span class="w-1.5 h-1.5 bg-gray-300 rounded-full animate-pulse ml-1" style="animation-delay:150ms"></span>
      <span class="w-1.5 h-1.5 bg-gray-200 rounded-full animate-pulse ml-1" style="animation-delay:300ms"></span>
    </span>
  </div>`;
  chatWindow.appendChild(pending);

  chatWindow.scrollTop = chatWindow.scrollHeight;
  inputField.value = '';
  setInputDisabled(true);

  fetch('/cfml/rag.cfm', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: `question=${encodeURIComponent(userMessage)}`
  })
    .then(response => response.text())
    .then(answer => {
      pending.remove();
      const botBubble = document.createElement('div');
      botBubble.className = 'text-left';
      botBubble.innerHTML = `<div class="inline-block bg-gray-200 text-gray-900 px-4 py-2 rounded-lg max-w-full">${formatAnswer(answer)}</div>`;
      chatWindow.appendChild(botBubble);
      chatWindow.scrollTop = chatWindow.scrollHeight;
    })
    .catch(err => {
      pending.remove();
      const errBubble = document.createElement('div');
      errBubble.className = 'text-left';
      errBubble.innerHTML = `<div class="inline-block bg-red-100 text-red-800 px-4 py-2 rounded-lg">Error: ${escapeHTML(err.message || 'Something went wrong')}</div>`;
      chatWindow.appendChild(errBubble);
      chatWindow.scrollTop = chatWindow.scrollHeight;
    })
    .finally(() => setInputDisabled(false));
}

function initChatUI() {
  const inputField = document.getElementById('userInput');
  const chatWindow = document.getElementById('chatWindow');
  const clearBtn = document.getElementById('clearBtn');

  if (inputField) {
    inputField.addEventListener('keydown', (e) => {
      if (e.key === 'Enter' && !e.shiftKey) {
        e.preventDefault();
        sendMessage();
      }
    });
  }
  if (clearBtn) {
    clearBtn.addEventListener('click', () => {
      chatWindow.innerHTML = '';
      inputField.focus();
    });
  }
}

document.addEventListener('DOMContentLoaded', initChatUI);
