/*
 * Toph forms: submit in the page instead of navigating away.
 *
 * Every form works without this file as a plain <form method="post">. This
 * script only upgrades it. It sends the same urlencoded body the browser
 * would, which keeps the request a CORS "simple request": no preflight, and
 * so no OPTIONS support needed on the receiving server.
 */
(function () {
  var TIMEOUT_MS = 20000;

  function init(form) {
    if (form.dataset.tophReady) return;
    form.dataset.tophReady = 'true';

    var started = Date.now();
    var status = form.querySelector('[data-toph-status]');
    var button = form.querySelector('button[type="submit"]');
    var elapsed = form.querySelector('input[name="elapsed_ms"]');

    function show(state, text) {
      status.dataset.state = state;
      // textContent, never innerHTML: the text may come from the server.
      status.textContent = text;
    }

    function busy(on) {
      form.setAttribute('aria-busy', on ? 'true' : 'false');
      button.disabled = on;
    }

    form.addEventListener('submit', function (event) {
      event.preventDefault();
      if (button.disabled) return;
      if (elapsed) elapsed.value = String(Date.now() - started);

      busy(true);
      show('sending', form.dataset.sending);

      var controller = new AbortController();
      var timer = setTimeout(function () { controller.abort(); }, TIMEOUT_MS);
      var readable = form.dataset.mode !== 'no-cors';

      fetch(form.action, {
        method: 'POST',
        mode: readable ? 'cors' : 'no-cors',
        body: new URLSearchParams(new FormData(form)),
        credentials: 'omit',
        referrerPolicy: 'strict-origin-when-cross-origin',
        signal: controller.signal
      }).then(function (response) {
        // A no-cors response is opaque: reaching the server is all we know.
        if (!readable) return { ok: true };
        return response.text().then(function (text) {
          var body = {};
          try { body = JSON.parse(text); } catch (e) { /* a plain page is fine */ }
          var failed = !response.ok || body.ok === false || body.success === false;
          return { ok: !failed, message: typeof body.message === 'string' ? body.message : '' };
        });
      }).then(function (result) {
        if (result.ok) {
          form.reset();
          started = Date.now();
          show('success', result.message || form.dataset.success);
        } else {
          show('error', result.message || form.dataset.error);
        }
      }).catch(function () {
        show('error', form.dataset.error);
      }).then(function () {
        clearTimeout(timer);
        busy(false);
      });
    });
  }

  document.querySelectorAll('form[data-toph-form]').forEach(init);
})();
