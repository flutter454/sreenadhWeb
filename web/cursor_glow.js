(function () {
  const cursor = document.createElement('div');
  cursor.id = 'premium-cursor-glow';
  document.body.appendChild(cursor);

  const style = document.createElement('style');
  style.innerHTML = `
    body {
      background: linear-gradient(180deg, #080511 0%, #1A1235 40%, #05030B 80%, #020106 100%) !important;
      margin: 0;
      height: 100vh;
    }
    flt-glass-pane {
      background: transparent !important;
      background-color: transparent !important;
    }
    #premium-cursor-glow {
      position: fixed;
      top: 0;
      left: 0;
      width: 70px;
      height: 70px;
      border-radius: 50%;
      pointer-events: none;
      background: radial-gradient(
        circle,
        rgba(184, 167, 245, 1) 0%,
        rgba(184, 167, 245, 0.85) 20%,
        rgba(169, 140, 255, 0.55) 45%,
        rgba(169, 140, 255, 0.2) 70%,
        rgba(169, 140, 255, 0) 100%
      );
      box-shadow:
        0 0 18px rgba(184, 167, 245, 0.35),
        0 0 45px rgba(169, 140, 255, 0.25),
        0 0 80px rgba(169, 140, 255, 0.15);
      mix-blend-mode: normal;
      will-change: transform;
      transform: translate(-50%, -50%);
      z-index: 99999;
      opacity: 0;
      transition: opacity 0.4s ease, box-shadow 0.3s ease;
    }
    #premium-cursor-glow.hover-scale {
      box-shadow:
        0 0 22px rgba(184, 167, 245, 0.45),
        0 0 55px rgba(169, 140, 255, 0.32),
        0 0 95px rgba(169, 140, 255, 0.2);
    }
  `;
  document.head.appendChild(style);

  let mouseX = window.innerWidth / 2;
  let mouseY = window.innerHeight / 2;
  let cursorX = mouseX;
  let cursorY = mouseY;

  let currentScale = 1;
  let targetScale = 1;
  let isClicked = false;
  let isVisible = false;

  window.addEventListener('mousemove', (e) => {
    mouseX = e.clientX;
    mouseY = e.clientY;

    if (!isVisible) {
      cursor.style.opacity = '1';
      isVisible = true;
    }
  });

  window.addEventListener('mousedown', () => {
    isClicked = true;
  }, { capture: true });

  window.addEventListener('mouseup', () => {
    isClicked = false;
  }, { capture: true });

  window.addEventListener('pointerdown', () => {
    isClicked = true;
  }, { capture: true });

  window.addEventListener('pointerup', () => {
    isClicked = false;
  }, { capture: true });

  // Hover scale on interactive elements
  document.addEventListener('mouseover', (e) => {
    let isPointer = false;
    const path = e.composedPath();
    for (const el of path) {
      if (el.nodeType !== Node.ELEMENT_NODE) continue;

      if (
        el.tagName === 'A' ||
        el.tagName === 'BUTTON' ||
        el.closest?.('a') ||
        el.closest?.('button') ||
        el.closest?.('[role="button"]') ||
        window.getComputedStyle(el).cursor === 'pointer'
      ) {
        isPointer = true;
        break;
      }
    }

    if (isPointer) {
      targetScale = 1.08;
      cursor.classList.add('hover-scale');
    } else {
      targetScale = 1;
      cursor.classList.remove('hover-scale');
    }
  });

  document.addEventListener('mouseout', () => {
    targetScale = 1;
    cursor.classList.remove('hover-scale');
  });

  const lerp = (start, end, factor) => start + (end - start) * factor;

  const animate = () => {
    // Smooth LERP trailing with faster easing factor 0.35
    cursorX = lerp(cursorX, mouseX, 0.35);
    cursorY = lerp(cursorY, mouseY, 0.35);

    // Smooth scale lerp
    currentScale = lerp(currentScale, targetScale, 0.12);

    // Apply scaling shrink feedback during active mouse/pointer click down
    const finalScale = isClicked ? currentScale * 0.82 : currentScale;

    cursor.style.transform = `translate(-50%, -50%) translate3d(${cursorX}px, ${cursorY}px, 0) scale(${finalScale})`;

    requestAnimationFrame(animate);
  };

  animate();
})();