# The Sims 2 (Original Xbox) — ARM64 Port

[English](#english) | [Português](#português)

---

## English

**ARM64 Port | R36S / RK3326**

A native Linux ARM64 port built with static recompilation based on the Original Xbox version (`abilliontokens/sims2-recomp` reference), using SDL2, OpenGL ES, and NEON optimizations.

### Requirements

* Your own `.iso` or `.xiso` disc image of *The Sims 2* (**Original Xbox — USA / NTSC-U**).
* **PortMaster** installed.
* ARM64 hardware with a compatible OpenGL ES GPU (tested on RK3326 / R36S, 640×480).

### Installation

1. Extract the release ZIP directly into your `ports` folder:
   * **dArkOS / ArkOS:** `EASYROMS/ports`
   * **ROCKNIX / AmberELEC:** `roms/ports`
   * **muOS / Knulli:** use your CFW's standard PortMaster `ports` directory.
2. Place your USA (NTSC-U) `.iso` or `.xiso` file inside `ports/sims2/gamedata/`.
3. Refresh your gamelist and launch *The Sims 2* from **Ports**.
4. On first launch, the launcher extracts the game files automatically with on-screen feedback; subsequent boots reuse the extracted files.

### Controls

* **Left Analog:** Move Sim / cursor
* **Right Analog:** Camera (inverted vertical)
* **D-Pad:** Navigation / menus
* **A:** Interact / Confirm
* **B:** Cancel / Back
* **X:** Build / Buy (`X` action)
* **Y:** Needs (`Y` action)
* **L1:** White button (rotate / switch left)
* **R1:** Black button (rotate / switch right)
* **L2:** Zoom Out
* **R2:** Zoom In
* **L3:** Left analog click
* **R3:** Right analog click
* **START:** Pause / Game menu
* **SELECT:** Game Back button
* **SELECT (2x quickly):** Open / close Quick Menu
* **SELECT + START:** Exit cleanly

### CFW Compatibility

- [x] dArkOS
- [ ] AmberELEC
- [x] muOS
- [ ] ROCKNIX
- [x] Knulli

### Additional Information

* Pre-release / release-candidate build.
* **R36S (1296 MHz):** ~XX–XX FPS across gameplay and in-game cutscenes.
* Automatic display resolution detection in the launcher.
* **Logs:** `ports/sims2/logs` (and profile log when enabled).

### Credits & Acknowledgments

* Documentation style and release formatting inspiration: **NextOS**
* Recompilation reference: [abilliontokens/sims2-recomp](https://github.com/abilliontokens/sims2-recomp)
* PortMaster community, SDL2, OpenGL ES / Mali-G31 drivers, and the RK3326 / R36S testing community.

### Support & Sponsors

If you'd like to support ongoing open-source ARM64 ports and testing infrastructure, consider sponsoring via [GitHub Sponsors](https://github.com/sponsors/Blucasd735).

### Releases

Check the **Releases** tab in this repository for the latest PortMaster ZIP builds.

---

## Português

**Port ARM64 | R36S / RK3326**

Port nativo para Linux ARM64 feito com recompilação estática baseado na versão de Original Xbox (referência `abilliontokens/sims2-recomp`), utilizando SDL2, OpenGL ES e otimizações NEON.

### Requisitos

* Sua própria imagem de disco `.iso` ou `.xiso` de *The Sims 2* (**Original Xbox — EUA / NTSC-U**).
* **PortMaster** instalado.
* Hardware ARM64 com GPU compatível com OpenGL ES (testado em RK3326 / R36S, 640×480).

### Instalação

1. Extraia o ZIP do release diretamente na pasta `ports` do seu sistema:
   * **dArkOS / ArkOS:** `EASYROMS/ports`
   * **ROCKNIX / AmberELEC:** `roms/ports`
   * **muOS / Knulli:** utilize a pasta `ports` padrão do PortMaster na sua CFW.
2. Coloque o arquivo `.iso` ou `.xiso` (USA / NTSC-U) dentro de `ports/sims2/gamedata/`.
3. Atualize a lista de jogos e abra *The Sims 2* em **Ports**.
4. Na primeira execução, o launcher extrai os arquivos automaticamente com feedback na tela; as próximas inicializações reaproveitam os arquivos extraídos.

### Controles

* **Analógico Esquerdo:** Mover Sim / cursor
* **Analógico Direito:** Câmera (vertical invertida)
* **D-Pad:** Navegação / menus
* **A:** Interagir / Confirmar
* **B:** Cancelar / Voltar
* **X:** Construir / Comprar (Ação `X`)
* **Y:** Necessidades (Ação `Y`)
* **L1:** Botão White (girar / alternar esquerda)
* **R1:** Botão Black (girar / alternar direita)
* **L2:** Zoom Out (afastar câmera)
* **R2:** Zoom In (aproximar câmera)
* **L3:** Clique analógico esquerdo
* **R3:** Clique analógico direito
* **START:** Pausa / Menu do jogo
* **SELECT:** Back do jogo
* **SELECT (2x rápido):** Abrir / fechar Quick Menu
* **SELECT + START:** Sair com segurança

### Compatibilidade com CFW

- [x] dArkOS
- [ ] AmberELEC
- [x] muOS
- [ ] ROCKNIX
- [x] Knulli

### Informações Adicionais

* Build em pré-lançamento / release candidate.
* **R36S (1296 MHz):** ~XX–XX FPS em gameplay e cutscenes in-game.
* Detecção automática de resolução de tela no launcher.
* **Logs:** `ports/sims2/logs` (e log de perfil quando ativado).

### Créditos e Agradecimentos

* Inspiração de documentação e formatação de release: **NextOS**
* Referência de recompilação: [abilliontokens/sims2-recomp](https://github.com/abilliontokens/sims2-recomp)
* Comunidade PortMaster, SDL2, drivers OpenGL ES / Mali-G31 e comunidade de testes RK3326 / R36S.

### Apoio e Patrocínio

Se quiser apoiar o desenvolvimento contínuo de ports ARM64 open-source e a infraestrutura de testes, considere patrocinar pelo [GitHub Sponsors](https://github.com/sponsors/Blucasd735).

### Releases

Acesse a aba **Releases** deste repositório para baixar os pacotes ZIP mais recentes do PortMaster.