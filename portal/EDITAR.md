# Portal Autodomo: como editar

Publicado em **https://www.autodomo.com.br/portifolio/**.
Tudo é estático: um único `index.html` com CSS e JS embutidos, mais imagens e vídeos nesta pasta.
Não há build. Editou, publicou.

## 1. Onde está cada coisa no `index.html`

Cada página é uma `<section class="pg" id="pg-NOME">` e abre pelo link `#NOME`.
Procure pelo id (Ctrl+F) em vez de confiar no número da linha.

| Página (`#`) | `id` da seção | Projeto de origem (tem `PORTAL_AUTODOMO.md`) |
|---|---|---|
| Início | `pg-inicio` | este repositório; cartões vêm do array `F` no `<script>` final |
| IoT | `pg-iot` | `autodomo_tago_io` |
| Projetos | `pg-projetos` | `topografia-app-new-2` (Autodomo Projetos) |
| TopografiaApp | `pg-topografiaapp` | `topografia-app-new-2` (aplicativo) |
| Correção RTK | `pg-rtk` | `ntrip_caster` (Topog RTK), `esp_idf_rtk` (receptor) |
| Casa inteligente | `pg-casa` | `autodomo-cloud` (preços) e `autodomo-mobile` (app) |
| AutoDomo 360° | `pg-tours360` | `autodomo-tours-site` |
| Engenharia | `pg-engenharia` | este repositório (`README.md`, currículos) |
| Economia | `pg-economia` | um bloco por caso; a origem de cada número está na tabela 3 |
| Vídeos | `pg-videos` | array `V` no `<script>` final |
| Rodapé (CNPJ, telefone, e-mails) | `<footer>` | `autodomo_tago_io/docs/empresa/README.md` |

### Dados no `<script>` do final da página

| Array | O que é | Formato de cada item |
|---|---|---|
| `F` | cartões das frentes na página inicial | `{id, t: título, img, tag, dev: 1 se em desenvolvimento, d: descrição}` |
| `V` | todos os vídeos (página Vídeos e listas de cada frente) | `['grupo', 'IDdoYouTube', 'Título', 'Frase curta']` |
| `G` | botões de filtro da página Vídeos | `['grupo', 'Rótulo']` |
| `D` | botões dos painéis de demonstração do IoT | `['Rótulo', 'slug']` → `https://iot.autodomo.com.br/p/slug` |
| `T` | títulos dos slides da AutoDomo 360° | um texto por slide, na ordem de `slides/t360-NN.jpg` |

Grupos de vídeo em uso: `iot-seg`, `iot`, `proj`, `app` (TopografiaApp), `rtk`, `casa`, `t360`.

## 2. Arquivos de mídia

| Pasta | Conteúdo |
|---|---|
| `img/` | fotos das frentes e `logo.png` |
| `thumbs/ID.jpg` | miniatura de cada vídeo do YouTube (o nome é o ID) |
| `slides/t360-NN.jpg` | slides da AutoDomo 360°, exportados do PowerPoint |
| `v/NOME.mp4` + `v/NOME.jpg` | vídeos curtos tocados na própria página e o quadro de capa |

**Novo vídeo do YouTube:** adicione a linha em `V` e baixe a miniatura:

```bash
curl -o thumbs/ID.jpg https://i.ytimg.com/vi/ID/mqdefault.jpg
```

Antes, confira se o vídeo é público ou não listado: `https://www.youtube.com/oembed?url=https://youtu.be/ID` deve responder 200.
Vídeos privados não aparecem para o visitante.

**Novo vídeo local (`v/`):** reduza antes de colocar aqui:

```bash
ffmpeg -i entrada.mp4 -vf scale=1280:-2 -c:v libx264 -crf 30 -c:a aac -b:a 64k -movflags +faststart v/nome.mp4
ffmpeg -ss 3 -i v/nome.mp4 -frames:v 1 -q:v 3 v/nome.jpg
```

## 3. Números de economia (página `#economia`)

| Caso | Números | De onde vieram |
|---|---|---|
| Casa de 166 m² | ≈21 h × 6 min, R$ 6,75 | vídeo da Laís (`topografia-app-new-2`); 21 h é **hipótese** de 0,15 HH/m² |
| 2 km de rede 13,8 kV | 40 a 80 h × 1 min 18 s, US$ 0,25 | vídeo da Laís; 20 a 40 h/km é **referência de mercado** |
| Iluminação pública | 10.513 × 8.651 kWh, 17,7% | demo `iot.autodomo.com.br/luz/iluminacao-demo` (**dados simulados**) |
| Comissionamento | ≈4 dias, 24 h, 500+ | experiência individual de Elton Silva (não é case da empresa) |
| Custo de entrada | R$ 0, 14 dias | planos de cada produto |

Regras do material (vêm do briefing): não inventar cliente, número, certificação ou resultado;
separar portfólio da empresa, experiência individual, proposta e solução em desenvolvimento;
não dizer que os produtos já estão integrados entre si.

**Fica fora do portal (público):** proposta e preços da Vale, apresentação da Equatorial, vídeos com dados da SE0218,
os 4 vídeos privados (AvBb3n_rH30, Nu_joEcLYFY, ga1QCiRNke0, RKKL7N6prfU) e preços provisórios.

## 4. Ver antes de publicar

```bash
cd portal && python -m http.server 8000
# abra http://localhost:8000/#inicio
```

## 5. Publicar

```bash
bash portal/deploy.sh
```

O script empacota esta pasta, gera uma chave RSA temporária, entra no servidor EC2 "AutoDomo" pelo
EC2 Instance Connect e troca `/DATA/AppData/siteAutodomo/portifolio/` pela versão nova.
A página inicial do site (`/DATA/AppData/siteAutodomo/index.html`) não é tocada.
Precisa do `aws` CLI logado na conta da Autodomo.
