interface HomeScreenActions {
  onCreateSession: () => Promise<void>;
}

export function renderHomeScreen(root: HTMLElement, actions: HomeScreenActions): void {
  root.innerHTML = `
    <main class="shell">
      <header class="topbar">
        <a class="brand" href="/" aria-label="Byte and Fix home">
          <span class="brand-mark">B<span>&</span>F</span>
          <span>BYTE <span class="muted">&</span> FIX</span>
        </a>
        <span class="status"><span class="status-dot"></span> WEB FOUNDATION</span>
      </header>
      <section class="hero" aria-labelledby="hero-title">
        <div class="eyebrow">COMPUTER REPAIR SIMULATOR</div>
        <h1 id="hero-title">Every problem<br /><span>has a solution.</span></h1>
        <p class="intro">Your workshop. Your tools. Your reputation. The next chapter of Byte & Fix starts here.</p>
        <button class="primary-button" id="new-session" type="button">Initialize workshop <span aria-hidden="true">↗</span></button>
        <p class="footnote" id="session-feedback" role="status">Foundation build · Session systems coming online</p>
      </section>
      <footer class="footer"><span>BYTE & FIX</span><span>BUILD 0.1.0 · WEB REWRITE</span></footer>
    </main>
  `;

  const button = root.querySelector<HTMLButtonElement>('#new-session');
  const feedback = root.querySelector<HTMLParagraphElement>('#session-feedback');

  button?.addEventListener('click', async () => {
    if (!feedback || !button) return;
    button.disabled = true;
    feedback.textContent = 'Initializing workshop…';
    try {
      await actions.onCreateSession();
      feedback.textContent = 'Workshop session created and saved locally.';
    } catch {
      feedback.textContent = 'Could not save the session. Please try again.';
    } finally {
      button.disabled = false;
    }
  });
}
