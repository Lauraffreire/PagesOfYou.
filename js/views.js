/* Entrada, biblioteca, leitura, área pessoal e propostas. */
function home() {
  if (main.querySelector('.brand-landing')) return;
  const books = [
    ['red', 'right'], ['wine', 'right'], ['ink', 'left'],
    ['wine', 'left'], ['ink', 'right'], ['red', 'left']
  ];
  main.innerHTML = `<section class="brand-landing" aria-labelledby="landing-title">
    <div class="brand-books" aria-hidden="true">
      ${books.map(([color, side]) => `<span class="brand-book-edge edge-${side}" style="--cover:var(--poy-${color})">
        <svg viewBox="0 0 100 100" preserveAspectRatio="none">
          <path class="brand-book-cover" d="M0 4 96 0 100 20 99.8 79 96 99 0 97 .3 86 1 55 .3 14Z"/>
          <path class="brand-book-pages" d="M.3 14 94.6 11 96.7 27 96.5 72 94.9 87 .3 86 .6 61 0 49Z"/>
        </svg>
      </span>`).join('')}
    </div>
    <div class="brand-intro">
      <h1 id="landing-title" aria-label="Pages of You">${brandWordmark()}</h1>
      <p>Preserva e partilha memórias<br> de uma pessoa desaparecida.</p>
      <a class="brand-entry" href="#area">
        <svg class="brand-entry-cover" aria-hidden="true" viewBox="0 0 100 100" preserveAspectRatio="none">
          <path d="M0 6 3 0 97 1 100 7 98 94 95 100 4 100 0 95Z"/>
          <path d="M7 0 9 0 8.7 100 6.7 100Z M14 0 16 0 15.7 100 13.7 100Z"/>
        </svg>
        Aceder à área pessoal
        <svg class="brand-entry-arrow" aria-hidden="true" viewBox="0 0 100 100" preserveAspectRatio="none">
          <path d="M0 40 69 39 50 16 59 0 100 43 100 57 59 100 50 82 69 61 0 63Z"/>
        </svg>
      </a>
    </div>
  </section>`;
}

function library() {
  main.innerHTML =
    '<section class="page"><span class="eyebrow">Memórias que nos ligam</span><div class="section-head"><div><h1>A biblioteca</h1>' +
    '<p>Escolha um livro para conhecer as suas histórias.</p></div><label class="search"><span aria-hidden="true">⌕</span>' +
    '<input id="search" type="search" aria-label="Procurar uma pessoa" placeholder="Procurar uma pessoa…" value="' +
    e(query) + '"></label></div>' +
    '<div class="filters" aria-label="Categorias">' + ['Todos', 'Família', 'Amigos', 'Comunidade'].map(item =>
      '<button class="chip" data-filter="' + item + '" aria-pressed="' + (filter === item) + '">' + item +
      '</button>').join('') +
    '</div><div class="books" id="book-results"></div><p id="result-count" role="status" class="muted"></p></section>';
  updateResults();
  document.querySelector('#search').oninput = event => {
    query = event.target.value;
    updateResults();
  };
}

function reader(id) {
  const book = bookById(id);
  if (!accessible(book)) return missing();
  if (book.pages?.length || book.coverDesign || book.design ||
      book.memories.some(memory => memory.design) ||
      book.memories.every(memory => !memory.media)) {
    renderBookPreview(book, false);
    return;
  }
  page = Math.min(Math.max(page, 0), Math.max(book.memories.length - 1, 0));
  main.innerHTML = '<div class="page reader-page legacy-book-reader">' + back(owns(book) ? '#meus-livros' : '#inicio') +
    reading(book, book.memories[page]) + (book.memories.length > 1 ?
      '<div class="page-controls"><button class="button" data-action="previous" ' + (page === 0 ? 'disabled' : '') +
      '>Anterior</button><button class="button" data-action="next" ' + (page >= book.memories.length - 1 ? 'disabled' : '') +
      '>Seguinte</button></div>' : '') + (owns(book) ? '<div class="review-actions"><a class="button" href="#editar/' +
      e(id) + '">Editar</a></div><p class="code-label">Código do livro: ' + e(book.code) + '</p>' : '') + '</div>';
}

function area() {
  const options = [
    ['criar', 'Criar livro', 'M100 2h27v96h-27Z M172 2h27v96h-27Z M900 2h27v96h-27Z'],
    ['meus-livros', 'Meus livros', 'M850 2h28v96h-28Z'],
    ['codigo', 'Contribuir', 'M820 2h28v96h-28Z M900 2h28v96h-28Z'],
    ['recebidas', 'Memórias recebidas', 'M60 2h28v96h-28Z M130 2h28v96h-28Z']
  ];
  main.innerHTML = `<section class="stack-area" aria-labelledby="personal-area-title">
    <header class="stack-heading">
      <h1 id="personal-area-title">${cornerBrand()}</h1>
      <details class="stack-profile">
        <summary aria-label="Opções de perfil">
          <svg viewBox="0 0 24 24" width="28" height="28" aria-hidden="true">
            <circle cx="12" cy="7" r="5" fill="currentColor"/>
            <ellipse cx="12" cy="18" rx="7.5" ry="4" fill="currentColor"/>
          </svg>
        </summary>
        <div class="stack-profile-menu">
          <span>${e(user.name)}</span>
          <button type="button" class="text-button" data-action="logout">Terminar sessão</button>
        </div>
      </details>
    </header>
    <nav class="personal-book-stack" aria-label="Opções da área pessoal">
      ${options.map(([href, title, bands]) => `<a class="stack-book" href="#${href}" aria-label="${title}">
        <svg class="stack-spine" viewBox="0 0 1000 100" preserveAspectRatio="none" aria-hidden="true">
          <path fill="var(--cover)" d="M0 8 24 2H975L1000 8 982 94 962 98H30L14 94Z"/>
          <path fill="var(--bands)" d="${bands}"/>
        </svg>
        ${brandLettering(title)}
      </a>`).join('')}
    </nav>
  </section>`;
}

function myBooks() {
  main.dataset.section = 'my-books';
  const books = state.books.filter(owns).map(book => ({
    ...book,
    label: book.visibility === 'private' ? 'Privado' : 'Público',
    route: 'livro/', openLabel: 'Abrir livro', deleteAction: 'delete-book', deleteLabel: 'Eliminar livro'
  }));
  const drafts = (state.bookDrafts || []).filter(item => item.ownerId === user.id).map(({id, cache}) => ({
    ...cache.bookInfo, ...cache.values, id, coverDesign: cache.coverDesign,
    name: cache.values?.name || cache.bookInfo?.name || 'Livro sem título',
    label: 'Rascunho', route: 'rascunho/', openLabel: 'Continuar a editar',
    deleteAction: 'delete-book-draft', deleteLabel: 'Eliminar rascunho'
  }));
  const cover = book => designMarkup(book.coverDesign || defaultBookCover(book));
  const shelf = (items, id, heading, emptyText) =>
    '<div class="my-books-display">' +
    (items.length ? '<section class="owned-bookshelves shelf-book-list" aria-labelledby="' + heading + '">' +
      '<div class="shelf-book-detail" id="' + id + '" role="region" aria-labelledby="' + id + '-title" hidden></div>' +
      items.map((book, index) => '<div class="shelved-book"><div class="shelved-book-cover custom-book-thumbnail">' +
        '<div aria-hidden="true">' + cover(book) + '</div><button type="button" data-shelf-book="' + index +
        '" aria-controls="' + id + '" aria-expanded="false" aria-label="Ver detalhes de ' + e(book.name) +
        '"></button></div></div>').join('') +
      '</section>' : '<p>' + emptyText + '</p>') + '</div>';
  main.innerHTML = '<div class="page my-books-page identity-page">' + back() +
    '<nav class="identity-page-navigation" aria-label="Navegação da página">' + cornerBrand() + '</nav><div class="my-books-content">' +
    '<header class="my-books-heading"><h1 id="my-books-title" aria-label="Os meus livros">' + brandLettering('Os meus livros') + '</h1></header>' +
    shelf(books, 'owned-book-detail', 'my-books-title', 'Ainda não tens livros.') +
    '<section class="saved-drafts"><h2 id="saved-drafts-title">Rascunhos guardados</h2>' +
    shelf(drafts, 'draft-book-detail', 'saved-drafts-title', 'Ainda não tens rascunhos guardados.') +
    '</section></div></div>';

  bindBookShelf('owned-book-detail', books, cover);
  bindBookShelf('draft-book-detail', drafts, cover);
}

function bindBookShelf(id, items, cover) {
  const detail = document.getElementById(id);
  if (!detail) return;
  const shelf = detail.parentElement;
  let selectedCover;
  const restoreCover = () => {
    if (!selectedCover) return;
    selectedCover.closest('.shelved-book').hidden = false;
    selectedCover.setAttribute('aria-expanded', 'false');
  };
  const closeDetail = () => {
    detail.hidden = true;
    restoreCover();
    shelf?.getAnimations({subtree: true}).forEach(animation => {
      if (animation.id === 'shelf-cover-move') animation.cancel();
    });
    selectedCover?.focus();
    selectedCover = null;
  };
  shelf?.addEventListener('click', event => {
    const button = event.target.closest('[data-shelf-book]');
    if (!button) return;
    const book = items[Number(button.dataset.shelfBook)];
    const bookId = e(book.id);
    const animate = window.matchMedia('(prefers-reduced-motion: no-preference)').matches;
    const coverBounds = new Map();
    if (animate) {
      shelf.querySelectorAll('.shelved-book:not([hidden]) .shelved-book-cover').forEach(node => {
        coverBounds.set(node, node.getBoundingClientRect());
      });
    }
    restoreCover();
    selectedCover = button;
    button.setAttribute('aria-expanded', 'true');
    const slot = button.closest('.shelved-book');
    slot.before(detail);
    slot.hidden = true;
    detail.innerHTML = '<div class="featured-book"><div class="featured-book-cover custom-book-thumbnail" aria-hidden="true">' +
      cover(book) + '</div><div class="shelved-book-info">' +
      '<h2 id="' + id + '-title" tabindex="-1">' + e(book.name) + '</h2>' +
      '<span class="badge">' + book.label + '</span>' +
      '<a class="button" href="#' + book.route + bookId + '">' + book.openLabel + '</a>' +
      '<button type="button" class="text-button danger" data-action="' + book.deleteAction +
      '" data-id="' + bookId + '">' + book.deleteLabel + '</button></div></div>';
    detail.hidden = false;
    if (animate) {
      const featuredCover = detail.querySelector('.featured-book-cover');
      animateShelfCover(featuredCover, coverBounds.get(button.parentElement));
      for (const [node, bounds] of coverBounds) {
        if (node !== button.parentElement) animateShelfCover(node, bounds);
      }
    }
    detail.querySelector('h2').focus();
  });
  detail.addEventListener('keydown', event => {
    if (event.key === 'Escape') closeDetail();
  });
}

function animateShelfCover(cover, from) {
  cover.getAnimations().forEach(animation => {
    if (animation.id === 'shelf-cover-move') animation.cancel();
  });
  const to = cover.getBoundingClientRect();
  if (!from?.width || !to.width) return;
  const animation = cover.animate([
    {translate: (from.left - to.left) + 'px ' + (from.top - to.top) + 'px', scale: from.width / to.width},
    {translate: '0px 0px', scale: 1}
  ], {duration: 480, easing: 'cubic-bezier(.2, .75, .25, 1)'});
  animation.id = 'shelf-cover-move';
}

function deleteSavedBook(id, isDraft) {
  const allowed = () => isDraft ? (state.bookDrafts || []).some(item => item.id === id && item.ownerId === user?.id) : owns(bookById(id));
  if (!user || !allowed()) return;
  confirmDialog(isDraft ? 'Eliminar este rascunho?' : 'Eliminar este livro?',
    isDraft ? 'O rascunho será eliminado. O livro publicado mantém-se.' :
    'O livro e os pedidos associados serão eliminados online e deixarão de estar disponíveis nos dois sites. Esta ação não pode ser desfeita.', async () => {
      if (!user || !allowed()) return;
      if (!await (isDraft ? localTransaction : transaction)(() => {
        if (isDraft) state.bookDrafts = (state.bookDrafts || []).filter(item => item.id !== id || item.ownerId !== user.id);
        else {
          state.books = state.books.filter(book => book.id !== id);
          state.pending = state.pending.filter(item => item.bookId !== id);
          state.bookDrafts = (state.bookDrafts || []).filter(item => item.bookId !== id);
        }
      })) return;
      if (isDraft ? editorCache?.savedDraftId === id : editorCache?.key === 'book/' + id) {
        editorCache = null;
        draft = null;
        dirty = false;
      }
      myBooks();
      announce(isDraft ? 'Rascunho eliminado.' : 'Livro eliminado.');
    }, 'Eliminar', 'Cancelar');
}

async function saveBookDraft() {
  if (draftSaving || !user || !editorCache?.key.startsWith('book/')) return false;
  draftSaving = true;
  const generation = sessionGeneration;
  const wasInert = main.inert;
  main.inert = true;
  try {
  const form = document.querySelector('#book-form');
  if (form) editorCache.values = Object.fromEntries(new FormData(form));
  const id = editorCache.savedDraftId || uid();
  const cache = structuredClone({
    ...editorCache,
    savedDraftId: id
  });
  delete cache.designHistories;
  const bookId = cache.key.split('/')[1];
  if (bookId !== 'new' && !owns(bookById(bookId))) return false;
  if (!await localTransaction(() => {
      state.bookDrafts ||= [];
      const item = {
        id,
        ownerId: user.id,
        bookId: bookId === 'new' ? null : bookId,
        cache,
        updatedAt: new Date().toISOString()
      };
      const index = state.bookDrafts.findIndex(entry => entry.id === id && entry.ownerId === user.id);
      if (index < 0) state.bookDrafts.push(item);
      else state.bookDrafts[index] = item;
    })) return false;
  if (generation !== sessionGeneration) return false;
  editorCache.savedDraftId = id;
  dirty = false;
  const status = document.querySelector('#draft-state');
  if (status) status.textContent = 'Rascunho guardado';
  announce('Rascunho guardado neste navegador. Pode continuar em Meus livros.');
  return true;
  } finally {
    draftSaving = false;
    main.inert = wasInert;
  }
}

function resumeBookDraft(id) {
  const item = (state.bookDrafts || []).find(entry => entry.id === id && entry.ownerId === user.id);
  if (!item) return missing();
  if (item.bookId && !owns(bookById(item.bookId))) return missing();
  editorCache = structuredClone(item.cache);
  draft = null;
  history.replaceState(null, '', item.bookId ? '#editar/' + item.bookId : '#criar');
  editor('book', item.bookId || undefined);
  dirty = false;
  document.querySelector('#draft-state').textContent = 'Rascunho guardado';
}

function proposals() {
  main.dataset.section = 'received';
  const items = received();
  main.innerHTML = '<div class="page identity-page received-page">' + back() +
    '<nav class="identity-page-navigation" aria-label="Navegação da página">' + cornerBrand() + '</nav>' +
    '<h1 class="screen-brand" aria-label="Memórias recebidas">' + brandLettering('Memórias recebidas') + '</h1><div class="received-books">' + (items.length ? items.map(
        item => '<article><a class="received-book" href="#pedido/' + e(item.id) +
        '"><div><h2>Memória de ' + e(item.author) +
        '</h2><p>Para o livro de ' + e(bookById(item.bookId)?.name) +
        '</p></div><span class="received-book-action">Ver memória <i class="paper-arrow" aria-hidden="true"></i></span></a></article>').join('') :
      '<p>Não há memórias pendentes.</p>') + '</div></div>';
}

function proposalDetail(id, outgoing = false) {
  const item = (outgoing ? sent() : received()).find(entry => entry.id === id);
  const book = item && bookById(item.bookId);
  if (!item || !book) return missing();
  main.innerHTML = '<div class="page reader-page">' + back(outgoing ? '#enviadas' : '#recebidas', outgoing ?
      'Voltar às propostas enviadas' : 'Voltar às memórias recebidas') +
    '<div class="page-top"><h1>' + e(item.title) + '</h1><span class="badge">' + statusText(item.status) +
    '</span></div>' + reading(book, item, true) +
    (outgoing ? '<p class="notice">' + ({
        accepted: 'A memória já faz parte do livro.',
        rejected: 'O responsável recusou a proposta. O livro não foi alterado.',
        cancelled: 'Cancelou este pedido. O livro não foi alterado.'
      } [item.status] || 'Aguarda revisão. A memória ainda não está publicada.') +
      '</p><div class="panel-actions">' +
      (item.status === 'pending' ? '<button class="button secondary" data-action="withdraw" data-id="' + e(
        id) + '">Cancelar pedido</button>' : '') +
      (accessible(book) ? '<a class="button" href="#livro/' + e(book.id) + '">Ver livro</a>' : '') +
      '</div>' :
      '<div class="review-actions"><button class="button secondary" data-action="reject" data-id="' + e(id) +
      '">Recusar pedido</button>' +
      '<button class="button" data-action="accept" data-id="' + e(id) + '">Aceitar pedido</button></div>') +
    '</div>';
}

function codeForm() {
  main.dataset.section = 'contribute';
  main.innerHTML = '<div class="page auth-page identity-page identity-cover book-form-page contribute-cover">' + back() +
    '<section class="auth-card"><h1 aria-label="Contribuir">' + brandLettering('Contribuir') + '</h1>' +
    '<p>Introduza o código partilhado pelo responsável.</p><form id="code-form"><div class="field"><label for="code">Código do livro *</label>' +
    '<input id="code" name="code" required maxlength="60" placeholder="Ex.: POY-AMELIA" aria-describedby="code-error"></div>' +
    '<p id="code-error" class="form-error" role="alert"></p><button class="button">Abrir e adicionar memória <i class="paper-arrow" aria-hidden="true"></i></button></form>' +
    '</section></div>';
  document.querySelector('#code-form').onsubmit = event => {
    event.preventDefault();
    const code = new FormData(event.target).get('code').trim().toUpperCase();
    const book = state.books.find(item => item.code?.toUpperCase() === code);
    if (!accessible(book)) {
      document.querySelector('#code-error').textContent =
        'Código inválido ou livro indisponível. Confirme e tente novamente.';
      return;
    }
    navigate('#contribuir/' + book.id);
  };
}

/* 09. Editor em três colunas: navegação, livro e propriedades.
   Mantém o formulário original e a validação nativa, sem duplicar dados. */
