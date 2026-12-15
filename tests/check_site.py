"""Verifica o site num Chrome headless, com Supabase simulado e sem dados reais.

Executar: python tests/check_site.py (a partir de pages-of-you).
Não requer pacotes Python adicionais. CHROME_PATH permite escolher o navegador.
"""
import functools
import http.server
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import threading
import time
import urllib.request
import socket
import base64
import hashlib
import json
import struct
from urllib.parse import urlsplit

ROOT = Path(__file__).resolve().parents[1]
BASELINE = '--baseline' in sys.argv


def source_file(name):
    if BASELINE:
        return subprocess.check_output(['git', 'show', 'HEAD:' + name], cwd=ROOT).decode('utf-8')
    return (ROOT / name).read_text(encoding='utf-8')


MOCK = """
window.testErrors = [];
window.addEventListener('error', e => testErrors.push(e.message));
window.addEventListener('unhandledrejection', e => testErrors.push(String(e.reason)));
window.testCollection = {books: [], pending: [], history: []};
window.PoyCloud = {
  connection: () => ({auth: {
    getSession: async () => ({data: {session: null}}),
    onAuthStateChange: () => ({data: {subscription: {}}})
  }}),
  check: value => {if (value.error) throw value.error; return value.data;},
  accountId: async account => account.id,
  collection: async () => structuredClone(testCollection),
  commit: async (before, after) => {
    testCollection = structuredClone({books: after.books, pending: after.pending, history: after.history});
  },
  message: error => error.message || String(error)
};
"""
CHECKS = """
(async () => {
  const checks = [];
  const styles = [];
  const capture = label => {
    const selectors = ['body', 'main', 'h1', '.button', '.quiet-title', '.personal-book-stack', '.design-sheet', '.editor-properties'];
    styles.push([label, selectors.map(selector => {
      const node = document.querySelector(selector);
      if (!node) return [selector, null];
      const css = getComputedStyle(node);
      return [selector, ...['display', 'color', 'backgroundColor', 'fontFamily', 'fontSize', 'width', 'height', 'padding', 'position'].map(key => css[key])];
    })]);
  };
  const assert = (ok, label) => {if (!ok) throw Error(label); checks.push(label);};
  const wait = () => new Promise(resolve => setTimeout(resolve, 30));
  const go = async hash => {await navigate(hash, true); await wait();};
  try {
    while (!started || cloudLoading) await wait();
    const landing = main.querySelector('.brand-landing');
    const bounds = landing.getBoundingClientRect();
    const entry = landing.querySelector('.brand-entry');
    assert(landing.querySelectorAll('.brand-book-edge').length === 6 &&
      getComputedStyle(landing).backgroundColor === 'rgb(161, 59, 56)',
      'Entrada apresenta seis livros deitados e o fundo vermelho');
    assert(bounds.x === 0 && bounds.y === 0 &&
      Math.abs(bounds.width - innerWidth) < 1 && Math.abs(bounds.height - innerHeight) < 1 &&
      document.documentElement.scrollHeight === innerHeight &&
      document.documentElement.scrollWidth === innerWidth, 'Entrada ocupa todo o ecrã sem scroll');
    const target = entry.getBoundingClientRect();
    assert(entry.hash === '#area' && document.elementFromPoint(target.x + target.width / 2,
      target.y + target.height / 2)?.closest('a') === entry, 'Entrada abre a área pessoal');
    capture('inicio');
    await go('#biblioteca');
    assert(document.querySelector('#book-results'), 'Biblioteca e pesquisa');
    capture('biblioteca');
    await go('#criar');
    assert(main.querySelector('input[type="password"]'), 'Criação protegida por autenticação');
    capture('login');
    await session({id: 'test-owner', email: 'teste@example.test', user_metadata: {name: 'Teste'}});
    await go('#area');
    const areaBounds = main.querySelector('.stack-area').getBoundingClientRect();
    const stackBounds = main.querySelector('.personal-book-stack').getBoundingClientRect();
    assert(areaBounds.x === 0 && areaBounds.y === 0 &&
      Math.abs(areaBounds.width - innerWidth) < 1 && Math.abs(areaBounds.height - innerHeight) < 1 &&
      document.documentElement.scrollHeight === innerHeight &&
      stackBounds.width > 0 && stackBounds.height > 0,
      'Área pessoal ocupa todo o ecrã e mostra a pilha de livros');
    const links = [...main.querySelectorAll('.personal-book-stack a')];
    assert(links.map(link => link.hash).join(' ') === '#criar #meus-livros #codigo #recebidas',
      'Menu pessoal mantém os quatro percursos na ordem da referência');
    const profile = main.querySelector('.stack-profile');
    profile.querySelector('summary').click();
    assert(profile.open && profile.querySelector('[data-action="logout"]'), 'Menu de perfil inclui terminar sessão');
    await go('#criar');
    const form = document.querySelector('#book-start-form');
    assert(form.querySelector('.discovery-info').open && !form.querySelector('[name="discover-place"]'),
      'Perfil visível sem lugares');
    assert(form.querySelectorAll('[name="discover-likes"]').length === 12 &&
      form.querySelectorAll('[name="discover-traits"]').length === 10, 'Opções de gostos e personalidade');
    for (const value of ['Cinema','Música','Curiosa','Criativa']) form.querySelector('[value="'+value+'"]').click();
    const savedProfile = readBookInfo(form).discovery;
    assert(savedProfile.likes === 'Música, Cinema' && savedProfile.traits === 'Criativa, Curiosa',
      'Seleção múltipla no perfil');
    form.elements.creatorName.value = 'Teste';
    form.elements.name.value = 'Pessoa de teste';
    form.elements.relationship.value = 'Amiga';
    form.requestSubmit();
    await wait();
    assert(document.querySelector('#design-sheet'), 'Editor visual e capa');
    document.querySelector('.edit-book-information').click();
    assert(document.querySelectorAll('#book-info-form .profile-options input:checked').length === 4,
      'Reabrir informações com as opções selecionadas');
    closeModal();
    assert(getComputedStyle(document.querySelector('.editor-sidebar')).backgroundColor === 'rgb(255, 253, 253)',
      'Editor usa o branco da identidade do site');
    assert(getComputedStyle(document.querySelector('#atelier-photo'), '::file-selector-button').backgroundColor === 'rgb(239, 59, 45)',
      'Botão de adicionar fotografia usa o vermelho do site');
    assert(['.editor-sidebar', '.editor-properties'].every(selector => {
      const panel = getComputedStyle(document.querySelector(selector));
      return [panel.marginTop, panel.marginBottom, panel.marginLeft, panel.marginRight]
        .every(value => parseFloat(value) > 0) && panel.scrollbarColor !== 'auto';
    }), 'Os dois painéis têm margens e scroll personalizado');
    const editorSidebar = main.querySelector('.editor-sidebar');
    assert(editorSidebar.getBoundingClientRect().top > editorSidebar.querySelector('.back-link').getBoundingClientRect().bottom,
      'O painel esquerdo começa abaixo da seta');
    const initialSection = editorCache.designMode === 'cover' ? 'cover' : 'design';
    editorSidebar.querySelector('[data-design-section="cover"]').click();
    const coverTools = editorSidebar.querySelector('#cover-tools');
    const beforeCover = activeDesign().elements.length;
    coverTools.querySelector('[data-cover-detail="1"]').click();
    assert(!coverTools.hidden && activeDesign().elements.length === beforeCover + 2,
      'Editar capa na lateral e adicionar as duas linhas como elementos editáveis');
    document.querySelector('#design-undo').click();
    assert(activeDesign().elements.length === beforeCover, 'Desfazer a decoração da capa');
    editorSidebar.querySelector('[data-design-section="' + initialSection + '"]').click();
    capture('editor');
    document.querySelector('#edit-spine').click();
    const spineDialog = document.querySelector('#modal');
    assert(spineDialog.scrollHeight <= spineDialog.clientHeight, 'Editor de lombada sem deslocamento vertical');
    spineDialog.querySelector('.spine-close').click();
    assert(!spineDialog.open, 'Fechar o editor de lombada pelo botão superior');
    document.querySelector('#edit-spine').click();
    const spineOptions = [...document.querySelectorAll('[data-spine-format]')];
    assert(spineOptions.length === 6 && spineOptions.every(option => option.dataset.spineFormat !== 'site-outline'),
      'Apresentar os cinco detalhes disponíveis e a opção lisa');
    const spineForm = document.querySelector('#spine-form');
    const palette = ['#ef3b2d', '#570900', '#241816', '#fffdfd'];
    const spinePalette = ['#f4e6cc', '#f43220', '#680e0e', '#2b201d', '#fffdfd'];
    assert([...main.querySelectorAll('[data-cover-color]')].map(button => button.dataset.coverColor).join() === palette.join(),
      'A capa apresenta só as quatro amostras de cor');
    assert(['background', 'patternColor', 'color'].every(name =>
      [...spineForm.elements[name]].map(option => option.value).join() === spinePalette.join()),
      'Fundo, detalhes e letras usam a paleta das lombadas');
    spineForm.elements.background.value = '#680e0e';
    spineForm.elements.patternColor.value = '#f4e6cc';
    spineForm.elements.color.value = '#fffdfd';
    spineForm.elements.fontSize.value = '5.5';
    assert(spineForm.elements.fontSize.checkValidity(), 'Tamanho da lombada aceita valores abaixo de 14');
    spineOptions.find(option => option.dataset.spineFormat === 'site-top-lines').click();
    const spinePreview = document.querySelector('.spine-preview');
    assert(!spineForm.elements.corners && getComputedStyle(spinePreview).clipPath.startsWith('polygon('),
      'Usar bordas recortadas na edição da lombada');
    assert(getComputedStyle(spinePreview).backgroundColor === 'rgb(104, 14, 14)' &&
      getComputedStyle(spinePreview).borderTopLeftRadius === '0px' &&
      spineForm.elements.color.value === '#fffdfd' &&
      spineForm.elements.patternColor.value === '#f4e6cc', 'Combinar as faixas com a paleta das lombadas');
    spineForm.requestSubmit();
    document.querySelector('[data-decoration="paper-rose"]').click();
    const paper = activeDesign().elements.at(-1);
    assert(paper.type === 'postit' && paper.color === '#dc734a', 'Post-it inserido com o terracota da estante');
    activeDesign().elements.pop();
    for (const type of ['postit', 'shape']) {
      const item = {id: 'move-' + type, type, text: '', x: 50, y: 50, width: 120, height: 100, rotation: 0, color: '#eee6ce', fontSize: 22};
      activeDesign().elements.push(item);
      renderDesigner();
      const node = document.querySelector('[data-design-id="' + item.id + '"]');
      const sheet = document.querySelector('#design-sheet');
      node.setPointerCapture = () => {};
      sheet.onpointerdown({button: 0, target: node, clientX: 20, clientY: 20, pointerId: 1, preventDefault() {}});
      if (type === 'postit') assert(node.isContentEditable, 'Post-it permite escrever com um clique');
      assert(typeof node.onpointermove === 'function', 'Arrastar ativo: ' + type);
      node.onpointermove({clientX: 30, clientY: 30});
      node.onpointerup();
      assert(item.x > 50 && item.y > 50, 'Mover elemento: ' + type);
      activeDesign().elements = activeDesign().elements.filter(el => el.id !== item.id);
    }
    const photoInput = document.querySelector('#atelier-photo');
    const upload = new DataTransfer();
    const gif = Uint8Array.from(atob('R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7'), char => char.charCodeAt(0));
    upload.items.add(new File([gif], 'retrato.gif', {type: 'image/gif'}));
    photoInput.files = upload.files;
    await photoInput.onchange({target: photoInput});
    const portrait = activeDesign().elements.find(item => item.type === 'photo' && item.text === 'retrato.gif');
    const portraitOption = document.querySelector('#reading-portrait');
    assert(portraitOption.closest('.editor-tool-group') === document.querySelector('#atelier-photo').closest('.editor-tool-group') &&
      portraitOption.closest('.editor-tool-group').querySelector('#photo-reset'),
      'Adicionar fotografia, recorte e revelação ficam na mesma secção');
    assert(portraitOption.value === 'normal' && !portrait.readingPortrait, 'Fotografia normal por defeito');
    portraitOption.value = 'reveal';
    portraitOption.dispatchEvent(new Event('change'));
    assert(portrait.readingPortrait === true, 'A revelação gradual é ativada por fotografia');
    portraitOption.value = 'normal';
    portraitOption.dispatchEvent(new Event('change'));
    assert(portrait.readingPortrait === false, 'A escolha pode voltar à fotografia normal');
    portraitOption.value = 'reveal';
    portraitOption.dispatchEvent(new Event('change'));
    assert(document.querySelector('#book-form [name="visibility"]'), 'Visibilidade do livro');
    await saveBookDraft();
    assert(state.bookDrafts.length === 1, 'Guardar rascunho no navegador');
    const savedId = state.bookDrafts[0].id;
    dirty = false;
    editorCache = null;
    await go('#meus-livros');
    const draftCover = main.querySelector('.saved-drafts .owned-bookshelves [data-shelf-book]');
    const draftDetail = main.querySelector('#draft-book-detail');
    assert(main.querySelector('.my-books-heading a[href="#criar"]') && draftCover && draftDetail.hidden,
      'Os meus livros dá acesso à criação e à prateleira de rascunhos');
    draftCover.click();
    assert(!draftDetail.hidden && draftDetail.querySelector('a[href="#rascunho/' + savedId + '"]') &&
      draftDetail.querySelector('[data-action="delete-book-draft"]'),
      'Selecionar um rascunho abre o destaque e mostra as ações');
    draftDetail.dispatchEvent(new KeyboardEvent('keydown', {key: 'Escape'}));
    assert(draftDetail.hidden && document.activeElement === draftCover, 'Escape devolve o rascunho à prateleira');
    await go('#rascunho/' + savedId);
    assert(document.querySelector('#design-sheet'), 'Retomar rascunho');
    document.querySelector('#book-form').requestSubmit();
    await wait();
    assert(draft?.kind === 'book' && document.querySelector('[data-action="publish"]'), 'Pré-visualização do livro');
    const preview = document.querySelector('#flipbook');
    const openDraft = draft;
    const collection = PoyCloud.collection;
    cloudReady = false;
    PoyCloud.collection = async () => { throw Error('Falha temporária de ligação'); };
    await retryCloud();
    assert(!cloudReady && document.querySelector('#cloud-message').textContent === 'Falha temporária de ligação',
      'A nova tentativa mostra a causa da falha de ligação');
    PoyCloud.collection = collection;
    await retryCloud();
    assert(cloudReady && draft === openDraft && document.querySelector('#flipbook') === preview,
      'A ligação é recuperada sem fechar a pré-visualização nem perder o rascunho');
    publishDraft();
    document.querySelector('#confirm-operation').click();
    await wait();
    const book = state.books[0];
    assert(book?.name === 'Pessoa de teste', 'Publicar livro no serviço simulado');
    assert(book.spine?.format === 'site-top-lines' && book.spine.background === '#680e0e' &&
      book.spine.patternColor === '#f4e6cc' && book.spine.color === '#fffdfd' &&
      book.spine.fontSize === 5.5 && !Object.hasOwn(book.spine, 'corners'),
      'Publicar detalhes, cores e tamanho das letras da lombada');
    const shelfBook = {...book, id: 'shelf-test', name: 'Outro livro'};
    const nextBook = {...book, id: 'shelf-next', name: 'Livro vizinho'};
    const draftShelfItem = {id: 'draft-shelf-layout', ownerId: user.id, cache: {values: {name: 'Rascunho de teste'}}};
    state.bookDrafts.push(draftShelfItem);
    state.books.push(shelfBook, nextBook);
    await go('#meus-livros');
    const covers = main.querySelectorAll('.my-books-page > .my-books-display [data-shelf-book]');
    const detail = main.querySelector('#owned-book-detail');
    assert(covers.length === 3 && detail.hidden, 'Todos os livros começam na estante');
    if (covers[0].offsetTop === covers[2].offsetTop) {
      assert(document.scrollingElement.scrollHeight <= innerHeight + 1,
        'Uma prateleira de livros e outra de rascunhos cabem sem scroll');
    }
    covers[1].click();
    assert(!detail.hidden && covers[1].getAttribute('aria-expanded') === 'true' &&
      detail.querySelector('.featured-book-cover .design-sheet') &&
      detail.querySelector('a[href="#livro/shelf-test"]') &&
      detail.querySelector('[data-action="delete-book"][data-id="shelf-test"]'),
      'Selecionar uma capa mostra o livro em destaque, com acesso às ações');
    const shelf = main.querySelector('.owned-bookshelves');
    assert(location.hash === '#meus-livros' && getComputedStyle(covers[1].closest('.shelved-book')).display === 'none' &&
      getComputedStyle(covers[0].closest('.shelved-book')).display !== 'none' &&
      detail.parentElement === shelf && detail.nextElementSibling === covers[1].closest('.shelved-book') &&
      detail.querySelector('.shelved-book-info').offsetLeft > detail.querySelector('.featured-book-cover').offsetLeft,
      'O destaque ocupa o lugar do livro na prateleira com as informações ao lado');
    const info = detail.querySelector('.shelved-book-info');
    assert(!info.querySelector('.back-link') && info.clientWidth >= info.querySelector('.button').offsetWidth,
      'O botão de abertura cabe na coluna de informações');
    if (matchMedia('(prefers-reduced-motion: no-preference)').matches) {
      assert(detail.querySelector('.featured-book-cover').getAnimations().some(animation => animation.id === 'shelf-cover-move') &&
        covers[2].parentElement.getAnimations().some(animation => animation.id === 'shelf-cover-move'),
        'A capa selecionada e os restantes livros movem-se em conjunto');
    }
    detail.dispatchEvent(new KeyboardEvent('keydown', {key: 'Escape'}));
    assert(detail.hidden && document.activeElement === covers[1], 'Fechar detalhes devolve o foco à capa');
    state.books.splice(state.books.indexOf(shelfBook), 2);
    const extraBooks = Array.from({length: 50}, (_, index) => ({...book, id: 'overflow-book-' + index}));
    state.books.push(...extraBooks);
    myBooks();
    assert(document.scrollingElement.scrollHeight > innerHeight, 'Prateleiras adicionais podem ser percorridas com scroll');
    state.books.splice(state.books.indexOf(extraBooks[0]), extraBooks.length);
    state.bookDrafts.splice(state.bookDrafts.indexOf(draftShelfItem), 1);
    await go('#livro/' + book.id);
    assert(main.textContent.includes(book.name) || main.querySelector('.book-preview, .book-reader, .design-sheet'), 'Leitura do livro');
    const assertReaderFits = label => {
      const viewport = main.querySelector('.reading-viewport').getBoundingClientRect();
      const book = main.querySelector('#flipbook').getBoundingClientRect();
      const controls = main.querySelector('.page-controls').getBoundingClientRect();
      assert(document.scrollingElement.scrollHeight <= innerHeight + 1 &&
        book.width > 0 && book.top >= viewport.top - 1 && book.bottom <= viewport.bottom + 1 &&
        controls.bottom <= innerHeight + 1, label);
    };
    assertReaderFits('Livro fechado e controlos cabem no ecrã sem scroll');
    const portraitProgress = main.querySelector('.portrait-reading-note progress');
    assert(portraitProgress?.value === 0, 'A revelação começa com o livro fechado');
    main.querySelector('#flip-next').click();
    const flipbook = main.querySelector('#flipbook');
    const publishedPortrait = flipbook.querySelector('.reading-portrait img');
    assert(publishedPortrait && getComputedStyle(publishedPortrait).filter === 'blur(9px)',
      'A fotografia marcada começa desfocada no livro publicado');
    assert(flipbook.classList.contains('open') && flipbook.querySelectorAll('.atelier-spread > .atelier-page').length === 2,
      'Abrir a capa revela duas páginas');
    assertReaderFits('Livro aberto e controlos cabem no ecrã sem scroll');
    if (matchMedia('(prefers-reduced-motion: no-preference)').matches) {
      const leaf = flipbook.querySelector('.flip-leaf');
      assert(leaf?.querySelector('.flip-leaf-front.flip-cover') &&
        leaf.querySelector('.flip-leaf-back .inside-cover') && !leaf.querySelector('.flip-leaf-back .design-sheet') &&
        [...flipbook.querySelectorAll('.atelier-spread > .atelier-page > small')]
          .map(node => node.textContent).join(',') === '1,2',
        'A capa abre com o verso liso e a dupla mantém as páginas 1 e 2 na ordem do editor');
      await Promise.all(leaf.getAnimations().map(animation => animation.finished));
      await wait();
      assert(!flipbook.querySelector('.flip-leaf'), 'A folha animada dá lugar às páginas de leitura');
      main.querySelector('#flip-prev').click();
      assert(flipbook.querySelector('.flip-cover').getAnimations().length > 0, 'Fechar o livro anima o regresso à capa');
    } else await new Promise(resolve => setTimeout(resolve, 250));
    assert(portraitProgress.value > 0, 'O tempo de leitura aumenta a nitidez do retrato');
    await session({id: 'test-collaborator', email: 'outra@example.test', user_metadata: {name: 'Outra pessoa'}});
    await go('#contribuir/' + book.id);
    const memoryForm = document.querySelector('#memory-form');
    assert(memoryForm && document.querySelector('#design-sheet'), 'Editor de colaboração');
    memoryForm.elements.author.value = 'Outra pessoa';
    editorCache.design.elements.push({id: 'test-text', type: 'text', text: 'Uma memória de teste', x: 20, y: 20, width: 300, height: 100, rotation: 0, color: '#333333', fontSize: 20});
    memoryForm.requestSubmit();
    await wait();
    assert(draft?.kind === 'memory', 'Pré-visualização da proposta');
    publishDraft();
    document.querySelector('#confirm-operation').click();
    await wait();
    assert(state.pending.length === 1, 'Enviar proposta para revisão');
    await session({id: 'test-owner', email: 'teste@example.test', user_metadata: {name: 'Teste'}});
    await go('#recebidas');
    assert(main.textContent.includes('Outra pessoa'), 'Consultar propostas recebidas');
    const proposal = state.pending[0];
    decide(proposal.id, true);
    document.querySelector('#confirm-operation').click();
    await wait();
    assert(state.history.some(item => item.id === proposal.id && item.status === 'accepted'), 'Aceitar contribuição');
    assert(bookById(book.id).memories.length === 1, 'Integrar memória no livro');
    assert(!testErrors.length, 'Sem erros JavaScript: ' + testErrors.join('; '));
    document.body.innerHTML = '<pre id="test-result">PASS\\n' + checks.join('\\n') + '\\nSTYLES:' + JSON.stringify(styles) + '</pre>';
  } catch (error) {
    document.body.innerHTML = '<pre id="test-result">FAIL: ' + String(error.stack || error).replace(/</g, '&lt;') + '\\n' + testErrors.join('\\n') + '</pre>';
  }
})();
"""


class Handler(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def do_GET(self):
        self.path = self.path.split('?', 1)[0]
        if self.path == '/test-mock.js' or self.path == '/test-checks.js':
            body = (MOCK if self.path == '/test-mock.js' else CHECKS).encode()
            self.send_response(200)
            self.send_header('Content-Type', 'text/javascript; charset=utf-8')
            self.end_headers()
            self.wfile.write(body)
        elif self.path == '/test.html':
            html = source_file('index.html')
            html = re.sub(r'    <script src="supabase/[^\"]+" defer></script>\n', '', html)
            html = html.replace('<head>', '<head><script src="/test-mock.js" defer></script>')
            html = html.replace('</head>', '<script src="/test-checks.js" defer></script></head>')
            self.send_response(200)
            self.send_header('Content-Type', 'text/html; charset=utf-8')
            self.end_headers()
            self.wfile.write(html.encode())
        elif self.path.endswith(('.css', '.js')):
            try:
                source = source_file(self.path.lstrip('/'))
            except (OSError, subprocess.CalledProcessError):
                self.send_error(404)
                return
            if self.path.endswith('.css'):
                source = re.sub(r"@import url\(['\"]https://fonts.googleapis.com/.*?\);", '', source)
            self.send_response(200)
            self.send_header('Content-Type', ('text/css' if self.path.endswith('.css') else 'text/javascript') + '; charset=utf-8')
            self.end_headers()
            self.wfile.write(source.encode())
        else:
            super().do_GET()


def evaluate(ws_url, expression):
    """Pedido CDP por WebSocket, apenas com a biblioteca padrão de Python."""
    url = urlsplit(ws_url)
    with socket.create_connection((url.hostname, url.port), timeout=5) as connection:
        key = base64.b64encode(os.urandom(16)).decode()
        connection.sendall((f'GET {url.path} HTTP/1.1\r\nHost: {url.netloc}\r\n'
                            'Upgrade: websocket\r\nConnection: Upgrade\r\n'
                            f'Sec-WebSocket-Key: {key}\r\nSec-WebSocket-Version: 13\r\n\r\n').encode())
        response = b''
        while not response.endswith(b'\r\n\r\n'):
            response += connection.recv(1)
        expected = base64.b64encode(hashlib.sha1((key + '258EAFA5-E914-47DA-95CA-C5AB0DC85B11').encode()).digest())
        if b' 101 ' not in response or expected.lower() not in response.lower():
            raise RuntimeError('Falha na ligação ao navegador de teste: ' + response.decode())
        payload = json.dumps({'id': 1, 'method': 'Runtime.evaluate', 'params': {'expression': expression, 'returnByValue': True}}).encode()
        mask = os.urandom(4)
        header = bytes([0x81, 0x80 | len(payload)]) if len(payload) < 126 else bytes([0x81, 0xfe]) + struct.pack('!H', len(payload))
        connection.sendall(header + mask + bytes(value ^ mask[i % 4] for i, value in enumerate(payload)))

        def read(size):
            data = b''
            while len(data) < size:
                part = connection.recv(size - len(data))
                if not part:
                    raise RuntimeError('O navegador fechou a ligação.')
                data += part
            return data

        while True:
            first, second = read(2)
            length = second & 127
            if length == 126:
                length = struct.unpack('!H', read(2))[0]
            elif length == 127:
                length = struct.unpack('!Q', read(8))[0]
            data = read(length)
            if first & 15 == 1:
                message = json.loads(data)
                if message.get('id') == 1:
                    return message.get('result', {}).get('result', {}).get('value')


def main():
    sys.stdout.reconfigure(encoding='utf-8')
    candidates = [os.environ.get('CHROME_PATH', ''),
                  'C:/Program Files/Google/Chrome/Application/chrome.exe',
                  'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe']
    browser = next((path for path in candidates if path and Path(path).is_file()), None)
    if not browser:
        raise SystemExit('Defina CHROME_PATH com o caminho de um navegador Chromium.')
    handler = functools.partial(Handler, directory=str(ROOT))
    with http.server.ThreadingHTTPServer(('127.0.0.1', 0), handler) as server:
        threading.Thread(target=server.serve_forever, daemon=True).start()
        with tempfile.TemporaryDirectory(prefix='poy-test-') as profile:
            process = subprocess.Popen([browser, '--headless', '--disable-gpu',
                                     '--no-first-run', '--no-default-browser-check',
                                     '--disable-background-networking',
                                     '--user-data-dir=' + profile, '--remote-debugging-port=0',
                                     f'http://127.0.0.1:{server.server_port}/test.html'],
                                    stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            result = None
            try:
                deadline = time.monotonic() + 30
                port_file = Path(profile) / 'DevToolsActivePort'
                while not port_file.exists() and time.monotonic() < deadline:
                    time.sleep(.1)
                port = int(port_file.read_text().splitlines()[0])
                while time.monotonic() < deadline:
                    with urllib.request.urlopen(f'http://127.0.0.1:{port}/json') as response:
                        pages = json.load(response)
                    page = next((item for item in pages if item.get('type') == 'page'), None)
                    if page:
                        result = evaluate(page['webSocketDebuggerUrl'], 'document.getElementById("test-result")?.textContent')
                        if result:
                            break
                    time.sleep(.1)
                if not result and page:
                    result = 'FAIL: Tempo excedido. ' + str(evaluate(page['webSocketDebuggerUrl'], 'JSON.stringify({errors:window.testErrors, text:document.querySelector("main")?.innerText})'))
            finally:
                process.terminate()
                process.wait(timeout=10)
                time.sleep(.3)
        server.shutdown()
    if not result:
        raise SystemExit('O navegador não terminou a verificação.')
    print(result)
    if not result.startswith('PASS'):
        raise SystemExit(1)


if __name__ == '__main__':
    main()
