import { readFile, writeFile } from 'node:fs/promises';
import path from 'node:path';

export async function writeOfflineApp(dist, template, notices) {
  const scripts = [];
  let html = template.replace(/^ *<!-- qrg-online .* -->\n/m, '');
  for (const [tag, file] of html.matchAll(/<link rel="stylesheet" href="\/(static\/[^"]+)">/g)) {
    const css = await readFile(path.join(dist, file), 'utf8');
    html = html.replace(tag, () => `<style>\n${css}\n</style>`);
  }
  for (const [tag, file] of html.matchAll(/<script src="\/(static\/[^"]+)" defer><\/script>/g)) {
    const source = await readFile(path.join(dist, file), 'utf8');
    scripts.push(`<script>\n${source.replace(/<\/script/gi, '<\\/script')}\n</script>`);
    html = html.replace(tag, '');
  }
  const icon = await readFile(path.join(dist, 'icon.png'), 'base64');
  const reader = await readFile(path.join(dist, 'static/zxing_reader.wasm'), 'base64');
  const embedded = [
    `<script id="qrg-offline-reader" type="application/octet-stream">${reader}</script>`,
    ...scripts,
    `<!--\n${notices.replaceAll('-->', '--&gt;')}\n-->`,
  ].join('\n');
  html = html.replaceAll('="/icon.png"', `="data:image/png;base64,${icon}"`);
  html = html.replace('</body>', () => `${embedded}\n</body>`);
  await writeFile(path.join(dist, 'QRG-offline.html'), html);
}
