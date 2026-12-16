(function () {
  // Open external links safely.
  document.querySelectorAll('a[href^="http"]').forEach(function (a) {
    try {
      if (a.hostname && a.hostname !== location.hostname) {
        a.setAttribute('target', '_blank');
        a.setAttribute('rel', 'noopener noreferrer');
      }
    } catch (e) {}
  });

  // Smooth anchor scrolling.
  document.querySelectorAll('a[href^="#"]').forEach(function (a) {
    a.addEventListener('click', function (e) {
      var id = a.getAttribute('href').slice(1);
      if (!id) return;
      var target = document.getElementById(id);
      if (target) {
        e.preventDefault();
        target.scrollIntoView({ behavior: 'smooth', block: 'start' });
        history.pushState(null, '', '#' + id);
      }
    });
  });

  // Local feedback dialog (works without backend)
  var bugBtn = document.getElementById('fl-bug');
  var dlg = document.getElementById('fl-dlg');
  var form = document.getElementById('fl-form');
  var closeBtn = document.getElementById('fl-close');
  var msg = document.getElementById('fl-msg');
  var pageInput = document.getElementById('fl-page');
  var fileInput = form ? form.querySelector('input[type="file"]') : null;
  var fileText = document.getElementById('fl-file-t');

  function openDlg() {
    if (!dlg) return;
    if (pageInput) pageInput.value = location.href;
    if (msg) msg.textContent = '';
    if (typeof dlg.showModal === 'function') dlg.showModal();
    else dlg.setAttribute('open', 'open');
  }
  function closeDlg() {
    if (!dlg) return;
    if (typeof dlg.close === 'function') dlg.close();
    else dlg.removeAttribute('open');
  }

  if (bugBtn) bugBtn.addEventListener('click', openDlg);
  if (closeBtn) closeBtn.addEventListener('click', closeDlg);
  if (dlg) dlg.addEventListener('click', function (e) {
    if (e.target === dlg) closeDlg();
  });

  if (fileInput && fileText) {
    fileInput.addEventListener('change', function () {
      var n = (fileInput.files && fileInput.files.length) || 0;
      fileText.textContent = n ? ('Выбрано файлов: ' + n) : 'Прикрепить скрин — по желанию';
    });
  }

  if (form) {
    form.addEventListener('submit', function (e) {
      e.preventDefault();
      var data = {
        kind: (form.querySelector('[name="kind"]') || {}).value || 'bug',
        page: (form.querySelector('[name="page"]') || {}).value || location.href,
        text: (form.querySelector('[name="text"]') || {}).value || '',
        nick: (form.querySelector('[name="nick"]') || {}).value || '',
        createdAt: new Date().toISOString()
      };
      try {
        var key = 'atlas_feedback';
        var list = JSON.parse(localStorage.getItem(key) || '[]');
        list.push(data);
        localStorage.setItem(key, JSON.stringify(list));
      } catch (err) {}

      // Also download as a file so user can send it manually if needed
      try {
        var blob = new Blob([JSON.stringify(data, null, 2)], {type: 'application/json'});
        var url = URL.createObjectURL(blob);
        var a = document.createElement('a');
        a.href = url;
        a.download = 'feedback-' + Date.now() + '.json';
        document.body.appendChild(a);
        a.click();
        a.remove();
        setTimeout(function(){ URL.revokeObjectURL(url); }, 500);
      } catch (err) {}

      if (msg) msg.textContent = 'Сохранено локально (файл feedback скачан).';
      form.reset();
      if (fileText) fileText.textContent = 'Прикрепить скрин — по желанию';
      setTimeout(closeDlg, 1200);
    });
  }

  // Make sure search input Enter doesn't break when no results
  var q = document.getElementById('q');
  if (q) {
    q.addEventListener('keydown', function (e) {
      if (e.key === 'Enter') {
        var res = document.getElementById('q-res');
        var link = res ? res.querySelector('a[href]') : null;
        if (link) { e.preventDefault(); location.href = link.getAttribute('href'); }
      }
    });
  }

  // Keep header dropdown panels inside the viewport.
  document.querySelectorAll('.hdr .dd').forEach(function (dd) {
    var panel = dd.querySelector('.dd-panel');
    if (!panel) return;
    function align() {
      panel.style.left = '';
      panel.style.right = '';
      var r = panel.getBoundingClientRect();
      if (r.right > window.innerWidth - 8) {
        panel.style.left = 'auto';
        panel.style.right = '0';
      }
    }
    dd.addEventListener('mouseenter', align);
    dd.addEventListener('focusin', align);
  });

  // Mobile navigation toggle
  var hdr = document.querySelector('.hdr');
  var menu = document.querySelector('.hdr .menu');
  if (hdr && menu && !document.querySelector('.nav-toggle')) {
    var toggle = document.createElement('button');
    toggle.type = 'button';
    toggle.className = 'nav-toggle';
    toggle.setAttribute('aria-label', 'Меню');
    toggle.setAttribute('aria-expanded', 'false');
    toggle.innerHTML = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M4 7h16M4 12h16M4 17h16"/></svg>';
    var hdrIn = hdr.querySelector('.hdr-in') || hdr;
    hdrIn.insertBefore(toggle, menu);

    function setMenu(open) {
      hdr.classList.toggle('menu-open', open);
      toggle.setAttribute('aria-expanded', String(open));
      toggle.setAttribute('aria-label', open ? 'Закрыть меню' : 'Меню');
    }
    toggle.addEventListener('click', function (e) {
      e.stopPropagation();
      setMenu(!hdr.classList.contains('menu-open'));
    });
    menu.addEventListener('click', function (e) {
      if (e.target.closest('a')) setMenu(false);
    });
    document.addEventListener('click', function (e) {
      if (hdr.classList.contains('menu-open') && !hdr.contains(e.target)) setMenu(false);
    });
    document.addEventListener('keydown', function (e) {
      if (e.key === 'Escape' && hdr.classList.contains('menu-open')) {
        setMenu(false);
        toggle.focus();
      }
    });
  }
})();
