const DUNGEONS = [
  {name:"E", mult:1, imgs:["../assets/monsters/E/01_rei-humildade.png","../assets/monsters/E/02_dragao-anciao.png","../assets/monsters/E/03_lich-supremo.png","../assets/monsters/E/04_colosso-de-pedra.png"]},
  {name:"D", mult:3, imgs:["../assets/monsters/D/13_hydra-infernal.png","../assets/monsters/D/14_anjo-caido.png","../assets/monsters/D/15_dragao-negro.png","../assets/monsters/D/16_rei-devorador.png"]},
  {name:"C", mult:8, imgs:["../assets/monsters/C/25_gigante-de-gelo.png","../assets/monsters/C/26_demonio-dos-chifres.png","../assets/monsters/C/27_cavaleiro-divino.png","../assets/monsters/C/28_vampiro-sombrio.png"]},
  {name:"B", mult:20, imgs:["../assets/monsters/B/39_yeti-de-gelo.png","../assets/monsters/B/40_lorde-vampiro.png","../assets/monsters/B/41_rainha-das-fadas.png","../assets/monsters/B/42_general-sombrio.png"]},
  {name:"A", mult:50, imgs:["../assets/monsters/A/53_ceifador-de-almas.png","../assets/monsters/A/54_necromante-sanguinario.png","../assets/monsters/A/55_guerreiro-das-sombras.png","../assets/monsters/A/56_monstro-56.png"]},
  {name:"S", mult:120, imgs:["../assets/monsters/S/69_senhor-das-matas.png","../assets/monsters/S/70_sacerdote-de-fogo.png","../assets/monsters/S/71_sombra-de-mineral.png","../assets/monsters/S/72_rei-lagarto.png"]},
  {name:"Nacional", mult:300, imgs:["../assets/monsters/Nacional/85_bruxa-das-trevas.png","../assets/monsters/Nacional/86_senhor-dos-lobos.png","../assets/monsters/Nacional/87_medivoro.png","../assets/monsters/Nacional/88_lantis-de-pedra.png"]},
  {name:"Monarca", mult:800, imgs:["../assets/monsters/Monarca/100_deus-monarca.png","../assets/monsters/Monarca/95_besta-divina.png","../assets/monsters/Monarca/96_dragao-da-apocalipse.png","../assets/monsters/Monarca/97_guardiao-do-trono.png"]},
];

const state = {
  level: 1, atk: 10, hp: 100, maxHp: 100, gold: 0,
  dungeon: null, monIndex: 0, monHp: 0, monMaxHp: 0, monGold: 0,
  upAtkCost: 10, upHpCost: 10, upLvlCost: 50,
};

function heroStats() {
  state.atk = Math.round(10 * Math.pow(1.14, state.level));
  state.maxHp = Math.round(100 * Math.pow(1.12, state.level));
  if (state.hp > state.maxHp) state.hp = state.maxHp;
}

function spawnMonster() {
  const d = state.dungeon;
  const i = state.monIndex % d.imgs.length;
  const baseHp = 94;
  state.monHp = Math.round(baseHp * d.mult * (1 + state.monIndex * 0.3));
  state.monMaxHp = state.monHp;
  state.monGold = Math.round(15 * d.mult * (1 + state.monIndex * 0.3));
  document.getElementById("monImg").src = d.imgs[i];
  document.getElementById("monName").textContent = "Monstro " + (state.monIndex + 1);
  log("Apareceu monstro em " + d.name);
}

function log(msg) {
  const el = document.getElementById("log");
  const p = document.createElement("div");
  p.textContent = msg;
  el.prepend(p);
  while (el.children.length > 20) el.removeChild(el.lastChild);
}

function showDmg(text, x, y) {
  const el = document.createElement("div");
  el.className = "dmg";
  el.textContent = text;
  el.style.left = x + "px"; el.style.top = y + "px";
  document.querySelector(".battle").appendChild(el);
  setTimeout(() => el.remove(), 1000);
}

function updateUI() {
  document.getElementById("lvl").textContent = state.level;
  document.getElementById("gold").textContent = state.gold;
  document.getElementById("power").textContent = state.atk + state.maxHp;
  document.getElementById("heroHpBar").style.width = (state.hp / state.maxHp * 100) + "%";
  document.getElementById("heroHpText").textContent = state.hp + " / " + state.maxHp;
  document.getElementById("monHpBar").style.width = (state.monHp / state.monMaxHp * 100) + "%";
  document.getElementById("monHpText").textContent = Math.max(0,state.monHp) + " / " + state.monMaxHp;
  document.getElementById("costAtk").textContent = state.upAtkCost;
  document.getElementById("costHp").textContent = state.upHpCost;
  document.getElementById("costLvl").textContent = state.upLvlCost;
  document.getElementById("upAtk").disabled = state.gold < state.upAtkCost;
  document.getElementById("upHp").disabled = state.gold < state.upHpCost;
  document.getElementById("upLvl").disabled = state.gold < state.upLvlCost;
}

function tick() {
  if (!state.dungeon) return;
  state.monHp -= state.atk;
  const monRect = document.getElementById("monImg").getBoundingClientRect();
  const battleRect = document.querySelector(".battle").getBoundingClientRect();
  showDmg("-" + state.atk, monRect.left - battleRect.left + 40, monRect.top - battleRect.top);
  document.getElementById("monImg").classList.remove("hit");
  void document.getElementById("monImg").offsetWidth;
  document.getElementById("monImg").classList.add("hit");
  if (state.monHp <= 0) {
    state.gold += state.monGold;
    const goldEl = document.getElementById("gold");
    goldEl.classList.remove("goldflash"); void goldEl.offsetWidth; goldEl.classList.add("goldflash");
    log("Derrotou monstro (+" + state.monGold + " ouro)");
    state.monIndex++;
    spawnMonster();
  }
  const dmg = Math.max(1, Math.round(state.monMaxHp * 0.001));
  state.hp -= dmg;
  const heroRect = document.getElementById("heroImg").getBoundingClientRect();
  showDmg("-" + dmg, heroRect.left - battleRect.left + 40, heroRect.top - battleRect.top);
  if (state.hp <= 0) {
    state.hp = state.maxHp;
    state.gold = Math.max(0, state.gold - 5);
    log("Derrotado! Reviveu (perdeu 5 ouro)");
  }
  updateUI();
}

function enterDungeon(d) {
  state.dungeon = d;
  state.monIndex = 0;
  document.getElementById("dungeonSelect").style.display = "none";
  document.getElementById("battle").style.display = "flex";
  document.getElementById("upgrades").style.display = "flex";
  spawnMonster();
  updateUI();
}

function buildDungeonGrid() {
  const grid = document.getElementById("dungeonGrid");
  DUNGEONS.forEach(d => {
    const card = document.createElement("div");
    card.className = "dungeon-card";
    card.innerHTML = '<img src="' + d.imgs[0] + '"><span>' + d.name + '</span>';
    card.addEventListener("click", () => enterDungeon(d));
    grid.appendChild(card);
  });
}

document.getElementById("upAtk").addEventListener("click", () => {
  if (state.gold >= state.upAtkCost) {
    state.gold -= state.upAtkCost;
    state.atk = Math.round(state.atk * 1.2);
    state.upAtkCost = Math.round(state.upAtkCost * 1.5);
    log("ATK melhorado"); updateUI();
  }
});
document.getElementById("upHp").addEventListener("click", () => {
  if (state.gold >= state.upHpCost) {
    state.gold -= state.upHpCost;
    state.maxHp = Math.round(state.maxHp * 1.2);
    state.hp = state.maxHp;
    state.upHpCost = Math.round(state.upHpCost * 1.5);
    log("HP melhorado"); updateUI();
  }
});
document.getElementById("upLvl").addEventListener("click", () => {
  if (state.gold >= state.upLvlCost) {
    state.gold -= state.upLvlCost;
    state.level++;
    heroStats();
    state.hp = state.maxHp;
    state.upLvlCost = Math.round(state.upLvlCost * 2);
    log("Nível " + state.level); updateUI();
  }
});
document.getElementById("backBtn").addEventListener("click", () => {
  state.dungeon = null;
  document.getElementById("dungeonSelect").style.display = "block";
  document.getElementById("battle").style.display = "none";
  document.getElementById("upgrades").style.display = "none";
});

heroStats();
state.hp = state.maxHp;
buildDungeonGrid();
updateUI();
setInterval(tick, 1000);
PY