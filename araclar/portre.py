#!/usr/bin/env python3
"""Tarihî kişi portreleri: parametreli, elle tasarlanmış vektör çizim (SVG).
Kullanım: python3 araclar/portre.py  -> sanat/portre/*.svg
Kurallar: karikatür yok, dönem kaynağına dayan (docs/oyun_gorsel/README.md, sinav_defteri)."""
import os

def portre(ad, ten="#c9966b", ten_golge="#a87650", ten_isik="#dcae84", sac="#1c1512", sakal=None, biyik=True,
           kaftan="#7a1f1c", kaftan_koyu="#56120f", yaka="#3b2a1c", kurk="#8a6a4a", baslik=None, yas=0, zemin=("#2a2119", "#15100c")):
    s = []
    a = s.append
    a('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512" width="512" height="512">')
    a('<defs>')
    a(f'<radialGradient id="zg" cx="50%" cy="38%" r="75%"><stop offset="0" stop-color="{zemin[0]}"/><stop offset="1" stop-color="{zemin[1]}"/></radialGradient>')
    a(f'<linearGradient id="tg" x1="0" x2="1"><stop offset="0" stop-color="{ten_isik}"/><stop offset="0.55" stop-color="{ten}"/><stop offset="1" stop-color="{ten_golge}"/></linearGradient>')
    a(f'<linearGradient id="kg" x1="0" x2="1"><stop offset="0" stop-color="{kaftan}"/><stop offset="1" stop-color="{kaftan_koyu}"/></linearGradient>')
    a('<linearGradient id="ag" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#f0cf7a"/><stop offset="0.5" stop-color="#d9a441"/><stop offset="1" stop-color="#9c6f22"/></linearGradient>')
    a('<clipPath id="kirp"><rect x="0" y="0" width="512" height="512" rx="18"/></clipPath>')
    a('</defs>')
    a('<g clip-path="url(#kirp)">')
    a('<rect width="512" height="512" fill="url(#zg)"/>')
    a('<circle cx="256" cy="210" r="190" fill="none" stroke="#d9a441" stroke-opacity="0.18" stroke-width="2"/>')
    # arkadaki saç (uzun, omuza dökülen)
    a(f'<path d="M150 190 C130 280 128 380 150 470 L205 470 C190 400 188 320 196 250 Z" fill="{sac}"/>')
    a(f'<path d="M362 190 C382 280 384 380 362 470 L307 470 C322 400 324 320 316 250 Z" fill="{sac}"/>')
    # omuzlar ve kaftan
    a('<path d="M60 512 C66 430 120 392 196 376 L316 376 C392 392 446 430 452 512 Z" fill="url(#kg)"/>')
    # kürk yaka
    a(f'<path d="M176 372 C200 352 232 344 256 344 C280 344 312 352 336 372 L352 412 C320 392 290 384 256 384 C222 384 192 392 160 412 Z" fill="{kurk}"/>')
    a(f'<path d="M176 372 C200 352 232 344 256 344 C280 344 312 352 336 372 L340 384 C312 366 284 360 256 360 C228 360 200 366 172 384 Z" fill="#000" fill-opacity="0.18"/>')
    # çapraz yaka (sağ yaka sol üstüne)
    a(f'<path d="M214 392 L256 512 L196 512 L168 410 Z" fill="{yaka}"/>')
    a(f'<path d="M298 392 L236 512 L330 512 L344 410 Z" fill="{yaka}"/>')
    a('<path d="M298 392 L236 512 L248 512 L308 396 Z" fill="url(#ag)"/>')
    a('<path d="M214 392 L256 512 L244 512 L204 396 Z" fill="url(#ag)" fill-opacity="0.85"/>')
    # boyun
    a('<path d="M218 318 L218 372 C236 392 276 392 294 372 L294 318 Z" fill="url(#tg)"/>')
    a('<path d="M218 330 C240 356 272 356 294 330 L294 352 C272 374 240 374 218 352 Z" fill="#000" fill-opacity="0.22"/>')
    # kulaklar
    a(f'<path d="M168 214 C154 208 150 232 158 250 C162 260 170 262 174 256 Z" fill="{ten}"/>')
    a(f'<path d="M344 214 C358 208 362 232 354 250 C350 260 342 262 338 256 Z" fill="{ten_golge}"/>')
    # yüz
    a('<path d="M172 196 C170 150 204 118 256 118 C308 118 342 150 340 196 C340 244 330 286 304 316 C290 332 274 340 256 340 C238 340 222 332 208 316 C182 286 172 244 172 196 Z" fill="url(#tg)"/>')
    # elmacık ve çene gölgeleri
    a('<path d="M340 196 C340 244 330 286 304 316 C290 332 274 340 256 340 C282 326 302 290 310 248 C316 220 318 190 312 160 C330 168 340 180 340 196 Z" fill="#000" fill-opacity="0.13"/>')
    a(f'<path d="M184 232 C196 250 214 258 228 256 C214 268 196 268 186 256 Z" fill="{ten_golge}" fill-opacity="0.35"/>')
    # saç çizgisi (alın)
    a(f'<path d="M170 204 C164 150 200 106 256 106 C312 106 348 150 342 204 C334 170 316 150 290 144 C270 140 242 140 222 144 C196 150 178 170 170 204 Z" fill="{sac}"/>')
    # kaşlar
    kas = sac if yas < 2 else "#cfc8be"
    a(f'<path d="M192 204 C204 194 226 192 240 200 L239 207 C226 202 206 203 194 211 Z" fill="{kas}"/>')
    a(f'<path d="M320 204 C308 194 286 192 272 200 L273 207 C286 202 306 203 318 211 Z" fill="{kas}"/>')
    # gözler (badem, sakin)
    for cx, yon in ((216, 1), (296, -1)):
        a(f'<path d="M{cx-20} 226 C{cx-10} 216 {cx+10} 215 {cx+21} 224 C{cx+10} 233 {cx-10} 234 {cx-20} 226 Z" fill="#f3ead9"/>')
        a(f'<circle cx="{cx+yon*1}" cy="225" r="7.6" fill="#3a2414"/>')
        a(f'<circle cx="{cx+yon*1}" cy="225" r="3.4" fill="#0d0806"/>')
        a(f'<circle cx="{cx+yon*1-2.4}" cy="222.4" r="1.5" fill="#fff" fill-opacity="0.85"/>')
        a(f'<path d="M{cx-22} 226 C{cx-10} 213 {cx+11} 212 {cx+23} 223" fill="none" stroke="#1a100a" stroke-width="3.2" stroke-linecap="round"/>')
        a(f'<path d="M{cx-18} 231 C{cx-8} 237 {cx+10} 237 {cx+19} 229" fill="none" stroke="{ten_golge}" stroke-width="1.6" stroke-linecap="round"/>')
        a(f'<path d="M{cx-20} 214 C{cx-8} 206 {cx+10} 206 {cx+22} 213" fill="none" stroke="{ten_golge}" stroke-width="1.4" stroke-opacity="0.7"/>')
    # burun
    a(f'<path d="M252 214 C248 240 244 262 238 276 C244 286 256 288 262 286 C268 288 276 284 278 276 C270 262 264 240 262 214 Z" fill="{ten_isik}" fill-opacity="0.5"/>')
    a(f'<path d="M262 216 C266 244 272 264 280 276 C276 286 268 290 260 288 C266 282 266 262 262 216 Z" fill="{ten_golge}" fill-opacity="0.75"/>')
    a(f'<path d="M238 277 C242 286 250 288 256 286 M262 287 C270 289 277 285 280 277" fill="none" stroke="#6b4428" stroke-width="2" stroke-linecap="round"/>')
    # ağız
    a('<path d="M234 306 C244 302 252 304 258 305 C264 304 272 302 282 306 C272 312 244 312 234 306 Z" fill="#9c5a48"/>')
    a('<path d="M232 306 C246 308 270 308 284 306" fill="none" stroke="#5a2e22" stroke-width="2" stroke-linecap="round"/>')
    a(f'<path d="M244 318 C252 321 264 321 272 318" fill="none" stroke="{ten_golge}" stroke-width="2" stroke-linecap="round"/>')
    if yas >= 1:
        a(f'<path d="M226 282 C220 292 220 300 224 308 M290 282 C296 292 296 300 292 308" fill="none" stroke="{ten_golge}" stroke-width="1.8" stroke-linecap="round"/>')
        a(f'<path d="M206 176 C230 170 282 170 306 176 M214 164 C236 159 276 159 298 164" fill="none" stroke="{ten_golge}" stroke-width="1.5" stroke-opacity="0.6" stroke-linecap="round"/>')
    kil = sakal or sac
    if biyik:
        a(f'<path d="M258 293 C246 290 232 294 222 306 C218 314 216 324 218 332 C224 320 232 308 246 302 C252 300 256 300 258 300 C260 300 264 300 270 302 C284 308 292 320 298 332 C300 324 298 314 294 306 C284 294 270 290 258 293 Z" fill="{kil}"/>')
    if sakal == "kisa":
        pass
    elif sakal:
        a(f'<path d="M196 284 C204 320 226 350 256 366 C286 350 308 320 316 284 C308 312 290 328 276 330 C268 324 262 322 256 322 C250 322 244 324 236 330 C222 328 204 312 196 284 Z" fill="{sakal}"/>')
        if yas >= 2:
            a(f'<path d="M226 344 C236 380 246 410 256 430 C266 410 276 380 286 344 C276 356 266 362 256 364 C246 362 236 356 226 344 Z" fill="{sakal}"/>')
    else:
        a(f'<path d="M246 326 C250 340 262 340 266 326 C262 332 250 332 246 326 Z" fill="{kil}"/>')
    # başlık
    if baslik == "tac":
        # Bilge Kağan'ın altın tacı (2001, Orhun): beş levhalı, ortada kanatlı kuş
        a('<path d="M166 168 C196 140 316 140 346 168 L346 140 C316 114 196 114 166 140 Z" fill="url(#ag)"/>')
        a('<path d="M166 168 C196 140 316 140 346 168" fill="none" stroke="#7a5516" stroke-width="2"/>')
        for x, h in ((186, 34), (220, 46), (256, 64), (292, 46), (326, 34)):
            y0 = 128 if x in (186, 326) else (120 if x in (220, 292) else 116)
            a(f'<path d="M{x-14} {y0+6} L{x-10} {y0-h+10} C{x-6} {y0-h} {x+6} {y0-h} {x+10} {y0-h+10} L{x+14} {y0+6} Z" fill="url(#ag)" stroke="#7a5516" stroke-width="1.5"/>')
        # kuş: gövde, açık kanatlar
        a('<path d="M256 62 C250 70 250 84 256 96 C262 84 262 70 256 62 Z" fill="#7a5516"/>')
        a('<path d="M254 78 C240 66 228 66 222 74 C234 76 244 84 252 92 Z M258 78 C272 66 284 66 290 74 C278 76 268 84 260 92 Z" fill="#7a5516"/>')
        a('<circle cx="256" cy="108" r="5" fill="#a8322a"/>')
        for x in (200, 228, 284, 312):
            a(f'<circle cx="{x}" cy="{146 if x in (200, 312) else 140}" r="3" fill="#7a5516"/>')
    elif baslik == "bork":
        # kürk kenarlı börk
        a('<path d="M172 176 C176 110 214 70 256 64 C298 70 336 110 340 176 C312 158 200 158 172 176 Z" fill="#5a3d28"/>')
        a('<path d="M256 64 C276 84 292 120 296 160 L318 164 C314 116 292 80 256 64 Z" fill="#000" fill-opacity="0.2"/>')
        a(f'<path d="M158 196 C164 160 200 148 256 148 C312 148 348 160 354 196 C340 182 300 176 256 176 C212 176 172 182 158 196 Z" fill="{kurk}"/>')
        a('<path d="M170 178 l6 10 M190 168 l5 12 M212 162 l4 12 M236 158 l3 13 M260 157 l1 13 M284 158 l-2 13 M306 162 l-4 12 M326 168 l-5 12 M342 178 l-6 10" stroke="#000" stroke-opacity="0.25" stroke-width="2" stroke-linecap="round"/>')
    a('</g>')
    a('<rect x="1" y="1" width="510" height="510" rx="18" fill="none" stroke="#d9a441" stroke-width="2"/>')
    a('</svg>')
    yol = os.path.join(os.path.dirname(__file__), "..", "sanat", "portre", ad + ".svg")
    open(yol, "w", encoding="utf-8").write("\n".join(s))
    return yol

if __name__ == "__main__":
    portre("bilge_kagan", baslik="tac", kaftan="#8a221c", kaftan_koyu="#5a120f", yaka="#2c2f52", kurk="#6b4a30")
    portre("bilge_tonga", sac="#d9d2c6", sakal="#d9d2c6", yas=2, baslik="bork", ten="#c08d64", ten_golge="#96673f", ten_isik="#d6a67c",
           kaftan="#3d4a5e", kaftan_koyu="#262f3e", yaka="#5a3d28", kurk="#b9a58a")
    print("tamam")
