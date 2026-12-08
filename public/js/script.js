//All 4 members
document.addEventListener('DOMContentLoaded', () => {
  const intro = document.getElementById('introOverlay');
  if (intro && !window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
    window.setTimeout(() => intro.classList.add('done'), 1750);
    window.setTimeout(() => intro.remove(), 2700);
  } else if (intro) intro.remove();


  const revealItems = document.querySelectorAll('.reveal');
  if ('IntersectionObserver' in window) {
    const observer = new IntersectionObserver(entries => {
      entries.forEach(entry => {
        if (entry.isIntersecting) {
          entry.target.classList.add('is-visible');
          observer.unobserve(entry.target);
        }
      });
    }, { threshold: 0.12 });
    revealItems.forEach(item => observer.observe(item));
  } else revealItems.forEach(item => item.classList.add('is-visible'));


  // registration fields
  const roleSelect = document.getElementById('registerRole');
  const rolePanels = document.querySelectorAll('[data-role-fields]');
  const syncRoleFields = () => {
    if (!roleSelect) return;
    rolePanels.forEach(panel => {
      const active = panel.dataset.roleFields === roleSelect.value;
      panel.hidden = !active;
      panel.querySelectorAll('input,select,textarea').forEach(control => {
        control.disabled = !active;
      });
    });
  };
  if (roleSelect) {
    roleSelect.addEventListener('change', syncRoleFields);
    syncRoleFields();
  }


  const clientType = document.getElementById('clientType');
  const organization = document.querySelector('input[name="organization_name"]');
  const syncOrganization = () => {
    if (!clientType || !organization) return;
    const needed = clientType.value === 'Organization' && roleSelect?.value === 'Client';
    organization.required = needed;
    organization.closest('label').hidden = roleSelect?.value !== 'Client';
  };
  clientType?.addEventListener('change', syncOrganization);
  roleSelect?.addEventListener('change', syncOrganization);
  syncOrganization();


  // authorization
  document.querySelectorAll('form').forEach(form => {
    const action = form.querySelector('input[name="action"][value="delete"]');
    if (action) form.addEventListener('submit', event => {
      if (!window.confirm('Are you sure you want to delete this record?')) event.preventDefault();
    });
  });

  const current = location.pathname.split('/').pop();
  document.querySelectorAll('nav a').forEach(link => {
    if (link.getAttribute('href')?.split('/').pop() === current) link.classList.add('active');
  });
});

