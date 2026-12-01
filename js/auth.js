/* Navegação protegida, diálogos e autenticação. */
function authReturnUrl() {
  if (!['http:', 'https:'].includes(location.protocol)) {
    const error = new Error('Abra o PagesOfYou no servidor local para continuar.');
    error.localAuthUrl = 'http://localhost:5500/' + location.hash;
    throw error;
  }
  const url = new URL(location.href);
  url.hash = '';
  return url.href;
}

function showAuthError(element, error) {
  element.textContent = PoyCloud.message(error);
  if (error?.localAuthUrl) {
    const link = document.createElement('a');
    link.href = error.localAuthUrl;
    link.textContent = 'Abrir formulário';
    element.append(' ', link);
  }
}

function back(href = '#area', text = 'Voltar à área pessoal') {
  return '<a class="back-link back-link-with-icon" href="' + e(href) + '" aria-label="' + e(text) + '">' +
    '<svg class="back-link-icon" viewBox="0 0 100 69" aria-hidden="true">' +
    '<path fill="currentColor" d="M99 28H34L51 12 42 1 1 30V39L42 68 51 56 34 41H99Z"/></svg></a>';
}

async function navigate(hash, allow = false) {
  if (cloudBusy || draftSaving) return;
  if (dirty && !allow) {
    if (editorCache?.key.startsWith('book/')) {
      if (!await saveBookDraft()) return;
      modalCancel = null;
      if (modal.open) modal.close();
      dirty = false;
      draft = null;
      editorCache = null;
      navigate(hash, true);
      return;
    }
    confirmDialog('Descartar estas alterações?', 'Tem alterações por guardar. Se sair, serão perdidas.',
  () => {
      dirty = false;
      draft = null;
      editorCache = null;
      navigate(hash, true);
    }, 'Sim, descartar', 'Continuar a editar');
    return;
  }
  if (allow) dirty = false;
  if (hash === location.hash) render();
  else location.hash = hash;
}

function confirmDialog(title, text, callback, yes = 'Sim, confirmar', no = 'Não, voltar') {
  const previous = modal.open ? document.querySelector('#modal-content').innerHTML : '';
  openModal('<h2 id="modal-title">' + e(title) +
    '</h2><p>' + e(text) + '</p><div class="panel-actions"><button class="button secondary" data-action="close-modal" autofocus>' +
    e(no) + '</button><button class="button" id="confirm-operation">' + e(yes) + '</button></div>');
  modalCancel = previous ? () => openModal(previous) : null;
  document.querySelector('#confirm-operation').onclick = async () => {
    modalCancel = null;
    modal.close();
    try { await callback(); }
    catch (error) { cloudNotice(PoyCloud.message(error)); }
  };
}

function closeModal() {
  modal.close();
  const callback = modalCancel;
  modalCancel = null;
  if (callback) callback();
}

async function session(account) {
  const nextUser = account ? { id: await PoyCloud.accountId(account), authId: account.id, email: account.email,
    name: account.user_metadata?.name || account.email?.split('@')[0] || 'A minha conta' } : null;
  if (user?.id !== nextUser?.id) {
    sessionGeneration++;
    state = { books: [], pending: [], history: [], bookDrafts: [] };
    draft = null;
    editorCache = null;
    dirty = false;
  }
  user = nextUser;
  cloudReady = false;
  await loadLocalDrafts();
  try { await refreshCloud(); }
  catch (error) { cloudNotice(PoyCloud.message(error)); }
}

function auth(register = false) {
  const title = register ? 'Criar conta' : 'Iniciar sessão';
  main.innerHTML = '<div class="page auth-page identity-page identity-cover book-form-page account-cover">' + back('#inicio', 'Voltar ao início') +
    '<section class="auth-card"><h1 aria-label="' + title + '">' + brandLettering(title) +
    '</h1><form id="auth-form">' +
    (register ?
      '<div class="field"><label for="account-name">Nome</label><input id="account-name" name="name" required maxlength="60" autocomplete="name"></div>' :
      '') +
    '<div class="field"><label for="email">Email</label><input id="email" name="email" type="email" required autocomplete="email" maxlength="150"></div>' +
    '<div class="field"><label for="password">Palavra-passe</label><div class="password-field">' +
    '<input id="password" name="password" type="password" required minlength="8" autocomplete="' + (register ? 'new-password' : 'current-password') + '">' +
    '</div>' +
    '</div>' +
    '<p class="form-error" id="auth-error" role="alert"></p>' +
    '<button class="button full-width">' + (register ? title : 'Entrar') + '</button></form>' +
    '<p class="auth-switch">' + (register ? 'Já tem conta? <a href="#login">Iniciar sessão</a>' :
      'Ainda não tem conta? <a href="#registar">Criar conta</a>') +
    '</p><p><a href="#recuperar">Recuperar palavra-passe</a></p></section></div>';
  document.querySelector('#auth-form').onsubmit = async event => {
    event.preventDefault();
    const data = Object.fromEntries(new FormData(event.target));
    const email = data.email.trim().toLowerCase();
    const error = document.querySelector('#auth-error');
    const submit = event.target.querySelector('button[type="submit"], button');
    submit.disabled = true;
    authOperation = true;
    error.textContent = '';
    try {
      const returnUrl = authReturnUrl();
      const client = await PoyCloud.connection();
      if (register) {
        if (!data.name.trim()) throw new Error('Indique o seu nome.');
        const result = PoyCloud.check(await client.auth.signUp({ email, password: data.password,
          options: { data: { name: data.name.trim() }, emailRedirectTo: returnUrl } }));
        if (result.session) {
          PoyCloud.check(await client.auth.signOut({ scope: 'local' }));
        }
        await navigate('#login', true);
        announce(result.session
          ? 'Registo concluído com sucesso. Inicie sessão.'
          : 'Registo concluído com sucesso. Confirme o email e inicie sessão.');
        return;
      }
      const result = PoyCloud.check(await client.auth.signInWithPassword({ email, password: data.password }));
      await session(result.user);
      navigate(loginDestination, true);
      announce('Sessão iniciada.');
    } catch (failure) { showAuthError(error, failure); }
    finally { submit.disabled = false; authOperation = false; }
  };
}

function recover() {
  main.innerHTML = '<div class="page auth-page identity-page identity-cover account-cover">' + back('#login', 'Voltar ao início de sessão') + cornerBrand() +
    '<section class="auth-card"><h1>' + (recoveryMode ? 'Nova palavra-passe' : 'Recuperar acesso') + '</h1>' +
    '<form id="recovery-form"><div class="field"><label for="recovery-value">' +
    (recoveryMode ? 'Nova palavra-passe' : 'Email') + '</label><input id="recovery-value" required ' +
    (recoveryMode ? 'type="password" minlength="8" autocomplete="new-password"' : 'type="email" autocomplete="email"') +
    '></div><p id="recovery-message" role="status"></p><button class="button">' +
    (recoveryMode ? 'Guardar palavra-passe' : 'Enviar email de recuperação') + '</button></form></section></div>';
  document.querySelector('#recovery-form').onsubmit = async event => {
    event.preventDefault();
    const value = document.querySelector('#recovery-value').value;
    const message = document.querySelector('#recovery-message');
    const submit = event.target.querySelector('button');
    submit.disabled = true;
    try {
      if (recoveryMode) {
        PoyCloud.check(await (await PoyCloud.connection()).auth.updateUser({ password: value }));
        recoveryMode = false;
        navigate('#area', true);
        announce('Palavra-passe atualizada.');
      } else {
        PoyCloud.check(await (await PoyCloud.connection()).auth.resetPasswordForEmail(value.trim(), {
          redirectTo: authReturnUrl()
        }));
        message.textContent = 'Se existir uma conta com este email, receberá uma ligação de recuperação.';
      }
    } catch (error) { showAuthError(message, error); }
    finally { submit.disabled = false; }
  };
}
