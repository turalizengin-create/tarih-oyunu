# Ötüken — Bozkırın Çağrısı (ön gösterim)

Göktürk bozkırında geçen, atlı okçuluk odaklı, tarih bilgisi içine işlenmiş 3B oyun. Godot 4.4, web ve mobil.

- Motor: Godot 4.4.1, Compatibility (WebGL2) çizici, GDScript.
- Kod `kod/`, veri `veri/cag1.json`, araçlar `araclar/`.
- Derleme: `araclar/derle.sh` → `cikti/web/`.
- Test: `python3 -m http.server 8765 --directory cikti/web` çalışırken `node araclar/ekran.js surus /tmp/ekran`.
- Tasarım belgeleri: `sinav_defteri` deposu, `claude/tender-johnson-nrrgap` dalı, `docs/oyun_*.md`.
