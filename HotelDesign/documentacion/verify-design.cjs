const fs = require('fs');
const path = require('path');
const assert = require('assert');
const crypto = require('crypto');
const { chromium } = require('C:/Users/slowd/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
const root = path.resolve(__dirname, '..');
const web = path.join(root, 'HotelSolaris.Web');
const out = path.join(__dirname, 'verification');
fs.mkdirSync(out, {recursive:true});
const baseline = JSON.parse(fs.readFileSync(path.join(__dirname,'design-baseline.json')));
for (const [name, hash] of Object.entries(baseline)) assert.equal(crypto.createHash('sha256').update(fs.readFileSync(path.join(root,name))).digest('hex'), hash, 'Protected file changed: '+name);
const rows = Array.from({length:26},(_,i)=>`<tr><td class="user-id">${i+1}</td><td>demo${i+1}</td><td>${i===0?'Ángela García':'Usuario Ejemplo '+(i+1)}</td><td>demo${i+1}@example.test</td><td>${i%2?'Recepcionista':'Administrador'}</td><td><span class="badge ${i%3?'active':'inactive'}">${i%3?'Activo':'Inactivo'}</span></td><td><div class="actions"><a href="#" class="action-link" aria-label="Editar">✎</a><button type="button" class="action-link warning">⊘</button></div></td></tr>`).join('');
function render(relative, userRows=rows) {
    const file = path.join(web,relative);
    let html = fs.readFileSync(file,'utf8').replace(/<%@[^]*?%>/g,'').replace(/<%=[^]*?%>/g,'preview');
    html = html.replace(/<asp:Literal\b([^]*?)\/>/g,(_,attrs)=> /ID="ltlUsuarios"/.test(attrs)?userRows:/ID="ltlNombreUsuario"/.test(attrs)?'Usuario de demostración':/ID="ltlRol"/.test(attrs)?'Administrador':'');
    html = html.replace(/<asp:LinkButton\b([^]*?)>([^]*?)<\/asp:LinkButton>/g,(_,attrs,content)=>'<a href="#" class="'+(attrs.match(/CssClass="([^"]*)"/)||[])[1]+'">'+content+'</a>');
    html = html.replace(/<asp:Panel\b([^]*?)>/g,(_,attrs)=>'<div class="'+(attrs.match(/CssClass="([^"]*)"/)||[])[1]+'">').replace(/<\/asp:Panel>/g,'</div>');
    html = html.replace(/<asp:[^>]*\/>/g,'');
    html = html.replace(/<link href="([^\"]+)" rel="stylesheet"\s*\/>/g,(_,url)=>'<style>'+fs.readFileSync(path.resolve(path.dirname(file),url),'utf8')+'</style>');
    html = html.replace(/<script src="([^\"]+)"><\/script>/g,(_,url)=>'<script>'+fs.readFileSync(path.resolve(path.dirname(file),url),'utf8')+'</script>');
    html = html.replace(/src="([^\"]+\.png)"/g,(_,url)=>'src="data:image/png;base64,'+fs.readFileSync(path.resolve(path.dirname(file),url)).toString('base64')+'"');
    // Preview is offline: no server, authentication or database is started.
    return html.replace(/@import url\([^)]*\);/g,'');
}
(async()=>{
    const browser = await chromium.launch({executablePath:'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe',headless:true});
    const page = await browser.newPage({viewport:{width:1440,height:1000}});
    const errors=[]; page.on('pageerror',e=>errors.push(e.message));
    await page.setContent(render('Modulos/Seguridad/RegistroUsuario.aspx'));
    await page.screenshot({path:path.join(out,'usuarios-desktop.png'),fullPage:true});
    assert.equal(await page.locator('#tablaUsuarios tbody tr:not([hidden]):not(.empty-row)').count(),10);
    await page.click('#usersNext');
    assert.equal(await page.locator('#usersPage').textContent(),'2');
    await page.selectOption('#usersPageSize','25');
    assert.equal(await page.locator('#tablaUsuarios tbody tr:not([hidden]):not(.empty-row)').count(),25);
    await page.fill('#txtBuscar','angela');
    assert.equal(await page.locator('#tablaUsuarios tbody tr:not([hidden]):not(.empty-row)').count(),1);
    await page.selectOption('#usersStatus','Activo');
    assert.equal(await page.locator('#tablaUsuarios tbody tr:not([hidden]):not(.empty-row)').count(),0);
    await page.fill('#txtBuscar','');
    await page.selectOption('#usersRole','Recepcionista');
    for(const text of await page.locator('#tablaUsuarios tbody tr:not([hidden]):not(.empty-row)').allTextContents()) { assert(text.includes('Recepcionista')); assert(!text.includes('Inactivo')); }
    await page.setViewportSize({width:390,height:844});
    await page.screenshot({path:path.join(out,'usuarios-mobile.png'),fullPage:true});
    assert(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth),'Mobile overflow');
    await page.click('.menu-toggle');
    assert.equal(await page.locator('.menu-toggle').getAttribute('aria-expanded'),'true');
    await page.screenshot({path:path.join(out,'menu-mobile.png'),fullPage:true});
    await page.keyboard.press('Escape');
    assert.equal(await page.locator('.menu-toggle').getAttribute('aria-expanded'),'false');
    await page.setContent(render('Modulos/Seguridad/RegistroUsuario.aspx','<tr class="empty-row"><td colspan="7">No hay usuarios registrados.</td></tr>'));
    assert.equal(await page.locator('#usersCount').textContent(),'0 registrados');
    assert.equal(await page.locator('#usersNext').isDisabled(),true);
    await page.setViewportSize({width:1440,height:1000});
    await page.setContent(render('Modulos/Dashboard/Dashboard.aspx'));
    await page.screenshot({path:path.join(out,'dashboard-desktop.png'),fullPage:true});
    assert(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth),'Dashboard overflow');
    assert.deepEqual(errors,[]);
    for (const original of fs.readdirSync(path.join(__dirname,'originals'))) {
        const name = original.replace(/\.txt$/,'');
        const modules = fs.readdirSync(path.join(web,'Modulos'));
        const folder = modules.find(dir=>fs.existsSync(path.join(web,'Modulos',dir,name)));
        const relative = path.join('Modulos',folder,name);
        const before = fs.readFileSync(path.join(__dirname,'originals',original),'utf8');
        const after = fs.readFileSync(path.join(web,relative),'utf8');
        const controls = html => [...html.matchAll(/<asp:[^>]+/g)].map(m=>m[0]).sort();
        assert.deepEqual(controls(after),controls(before),'Server controls changed: '+name);
        const logo = html => html.match(/<img class="brand-logo"[^>]+>/)[0];
        assert.equal(logo(after),logo(before),'Logo changed: '+name);
        const preview = await browser.newPage();
        await preview.setContent(render(relative));
        for (const width of [390,768,1440]) {
            await preview.setViewportSize({width,height:1000});
            const overflow = await preview.evaluate(()=>({width:innerWidth,scroll:document.documentElement.scrollWidth}));
            assert(overflow.scroll<=overflow.width, `${name}: overflow at ${width}: ${overflow.scroll}`);
        }
        for (const viewport of [{width:1366,height:768},{width:1280,height:600},{width:390,height:667},{width:844,height:390}]) {
            await preview.setViewportSize(viewport);
            const nav = await preview.locator('.sidebar').evaluate(el => {
                const links = [...el.querySelectorAll('.nav-link,.logout-button')];
                const box = el.getBoundingClientRect();
                el.scrollTop = 100;
                return { overflow: getComputedStyle(el).overflowY, scroll: el.scrollTop,
                    visible: links.every(link => { const rect = link.getBoundingClientRect(); return rect.top >= box.top && rect.bottom <= box.bottom; }) };
            });
            assert.equal(nav.overflow,'clip',name);
            assert.equal(nav.scroll,0,name);
            assert(nav.visible,`${name}: clipped navigation at ${viewport.width}x${viewport.height}`);
        }
        await preview.close();
    }
    await page.setContent(render('Modulos/Seguridad/RegistroUsuario.aspx', rows.split('</tr>').slice(0,3).join('</tr>')+'</tr>'));
    await page.screenshot({path:path.join(out,'usuarios-desktop.png'),fullPage:true});
    console.log(await page.locator('body').evaluate(el=>({font:getComputedStyle(el).fontFamily, margin:getComputedStyle(el).margin})));
    await browser.close();
    console.log('PASS: protected files, pagination, combined filters, accent-insensitive search, empty state, mobile menu, desktop/mobile overflow, JavaScript errors.');
})().catch(e=>{console.error(e);process.exit(1);});
