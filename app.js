(() => {
  const toggle = document.querySelector('[data-menu-toggle]');
  const nav = document.querySelector('[data-nav]');
  if (toggle && nav) {
    toggle.addEventListener('click', () => {
      const open = nav.classList.toggle('open');
      toggle.setAttribute('aria-expanded', open ? 'true' : 'false');
    });
  }

  // Tier filters
  const chips = document.querySelectorAll('[data-filter]');
  const cards = document.querySelectorAll('[data-strat]');
  const rows = document.querySelectorAll('[data-tier-row]');
  const active = { mech: 'all', place: 'all' };

  function applyFilters() {
    cards.forEach(card => {
      const mech = (card.dataset.mech || '').split(/\s+/);
      const place = (card.dataset.place || '').split(/\s+/);
      const mechOk = active.mech === 'all' || mech.includes(active.mech);
      const placeOk = active.place === 'all' || place.includes(active.place);
      card.style.display = (mechOk && placeOk) ? '' : 'none';
    });
    rows.forEach(row => {
      const visible = row.querySelectorAll('[data-strat]:not([style*="display: none"])').length;
      row.style.display = visible ? '' : 'none';
    });
  }

  chips.forEach(chip => {
    chip.addEventListener('click', () => {
      const group = chip.dataset.filterGroup;
      const value = chip.dataset.filter;
      if (!group) return;
      active[group] = value;
      document.querySelectorAll(`[data-filter-group="${group}"]`).forEach(c => c.classList.toggle('active', c.dataset.filter === value));
      applyFilters();
    });
  });

  // Simple search filter for cards with data-search
  const search = document.querySelector('[data-search]');
  if (search) {
    search.addEventListener('input', () => {
      const q = search.value.trim().toLowerCase();
      document.querySelectorAll('[data-searchable]').forEach(el => {
        const hay = (el.dataset.searchable || el.textContent || '').toLowerCase();
        el.style.display = !q || hay.includes(q) ? '' : 'none';
      });
    });
  }

  // TOC active state
  const tocLinks = Array.from(document.querySelectorAll('.toc a[href^="#"]'));
  const sections = tocLinks.map(a => document.querySelector(a.getAttribute('href'))).filter(Boolean);
  if (tocLinks.length && sections.length) {
    const onScroll = () => {
      let current = sections[0];
      for (const s of sections) {
        const r = s.getBoundingClientRect();
        if (r.top <= 130) current = s;
      }
      tocLinks.forEach(a => a.classList.toggle('active', a.getAttribute('href') === '#' + current.id));
    };
    document.addEventListener('scroll', onScroll, { passive: true });
    onScroll();
  }
})();
