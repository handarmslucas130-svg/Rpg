package com.sombradomonarca.app

import android.content.DialogInterface
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.ViewGroup
import android.widget.Button
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.ProgressBar
import android.widget.ScrollView
import android.widget.TextView
import androidx.appcompat.app.AlertDialog
import androidx.appcompat.app.AppCompatActivity
import org.json.JSONArray
import org.json.JSONObject

class MainActivity : AppCompatActivity() {

    private val handler = Handler(Looper.getMainLooper())
    private val tickRunnable = object : Runnable { override fun run() { tick(); handler.postDelayed(this, 1000) } }

    private val monImages = intArrayOf(R.drawable.mon1, R.drawable.mon2, R.drawable.mon3, R.drawable.mon4)
    private val monNames = arrayOf("Rei da Humildade", "Dragão Ancião", "Lich Supremo", "Colosso de Pedra")
    private val monHps = intArrayOf(94, 494, 2586, 30963)
    private val monGolds = intArrayOf(15, 107, 781, 15422)

    private var level = 1
    private var atk = 10
    private var hp = 100
    private var maxHp = 100
    private var gold = 0
    private var monIndex = 0
    private var monHp = 0
    private var monMaxHp = 0
    private var upAtkCost = 10
    private var upHpCost = 10
    private var upLvlCost = 50

    // Inventory: list of item ids. Equipped: slotKey -> itemId.
    private val inventory = mutableListOf<String>()
    private val equipped = mutableMapOf<String, String>()

    private lateinit var heroImg: ImageView
    private lateinit var monImg: ImageView
    private lateinit var heroHpBar: ProgressBar
    private lateinit var monHpBar: ProgressBar
    private lateinit var heroHpText: TextView
    private lateinit var monHpText: TextView
    private lateinit var monNameText: TextView
    private lateinit var lvlText: TextView
    private lateinit var goldText: TextView
    private lateinit var powerText: TextView
    private lateinit var logText: TextView
    private lateinit var btnAtk: Button
    private lateinit var btnHp: Button
    private lateinit var btnLvl: Button
    private lateinit var btnShop: Button
    private lateinit var btnInv: Button

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)

        heroImg = findViewById(R.id.heroImg)
        monImg = findViewById(R.id.monImg)
        heroHpBar = findViewById(R.id.heroHpBar)
        monHpBar = findViewById(R.id.monHpBar)
        heroHpText = findViewById(R.id.heroHpText)
        monHpText = findViewById(R.id.monHpText)
        monNameText = findViewById(R.id.monName)
        lvlText = findViewById(R.id.lvlText)
        goldText = findViewById(R.id.goldText)
        powerText = findViewById(R.id.powerText)
        logText = findViewById(R.id.logText)
        btnAtk = findViewById(R.id.btnAtk)
        btnHp = findViewById(R.id.btnHp)
        btnLvl = findViewById(R.id.btnLvl)

        // Add shop/inventory buttons programmatically if not in layout
        val parent = btnAtk.parent as? LinearLayout
        btnShop = Button(this).apply { text = "Loja" }
        btnInv = Button(this).apply { text = "Mochila" }
        parent?.addView(btnShop)
        parent?.addView(btnInv)

        loadSave()
        heroStats()
        hp = maxHp
        spawnMonster()
        updateUI()

        btnAtk.setOnClickListener { if (gold >= upAtkCost) { gold -= upAtkCost; atk = (atk * 1.2).toInt(); upAtkCost = (upAtkCost * 1.5).toInt(); log("ATK melhorado"); updateUI(); save() } }
        btnHp.setOnClickListener { if (gold >= upHpCost) { gold -= upHpCost; maxHp = (maxHp * 1.2).toInt(); hp = maxHp; upHpCost = (upHpCost * 1.5).toInt(); log("HP melhorado"); updateUI(); save() } }
        btnLvl.setOnClickListener { if (gold >= upLvlCost) { gold -= upLvlCost; level++; heroStats(); hp = maxHp; upLvlCost = upLvlCost * 2; log("Nível $level"); updateUI(); save() } }
        btnShop.setOnClickListener { showShop() }
        btnInv.setOnClickListener { showInventory() }

        handler.post(tickRunnable)
    }

    private fun heroStats() {
        atk = (10 * Math.pow(1.14, level.toDouble())).toInt()
        maxHp = (100 * Math.pow(1.12, level.toDouble())).toInt()
        if (hp > maxHp) hp = maxHp
        applyEquipped()
    }

    private fun applyEquipped() {
        var bonusAtk = 0
        var bonusHp = 0
        for ((_, id) in equipped) {
            val it = ShopCatalog.items.find { it.id == id } ?: continue
            bonusAtk += it.stats.getOrElse("atk") { 0 } + it.stats.getOrElse("esp") { 0 }
            bonusHp += it.stats.getOrElse("hp") { 0 } + it.stats.getOrElse("def") { 0 }
        }
        atk += bonusAtk
        maxHp += bonusHp
        if (hp > maxHp) hp = maxHp
    }

    private fun itemStatsText(it: ShopCatalog.Item): String {
        val parts = mutableListOf<String>()
        if (it.stats.containsKey("atk")) parts.add("ATK +${it.stats["atk"]}")
        if (it.stats.containsKey("def")) parts.add("DEF +${it.stats["def"]}")
        if (it.stats.containsKey("hp")) parts.add("HP +${it.stats["hp"]}")
        if (it.stats.containsKey("mana")) parts.add("Mana +${it.stats["mana"]}")
        if (it.stats.containsKey("esp")) parts.add("ESP +${it.stats["esp"]}")
        if (it.stats.containsKey("heal")) parts.add("Cura ${it.stats["heal"]}")
        return if (parts.isEmpty()) "" else " (${parts.joinToString(", ")})"
    }

    private fun spawnMonster() {
        val i = monIndex % monImages.size
        monHp = monHps[i]; monMaxHp = monHps[i]
        monImg.setImageResource(monImages[i])
        monNameText.text = monNames[i]
        log("Apareceu: " + monNames[i])
    }

    private fun log(msg: String) {
        val cur = logText.text.toString()
        logText.text = (msg + "\n" + cur).take(500)
    }

    private fun updateUI() {
        lvlText.text = "Nível $level"
        goldText.text = "Ouro $gold"
        powerText.text = "Poder ${atk + maxHp}"
        heroHpBar.max = maxHp; heroHpBar.progress = hp.coerceIn(0, maxHp)
        monHpBar.max = monMaxHp; monHpBar.progress = monHp.coerceIn(0, monMaxHp)
        heroHpText.text = "$hp / $maxHp"
        monHpText.text = "${monHp.coerceAtLeast(0)} / $monMaxHp"
        btnAtk.isEnabled = gold >= upAtkCost
        btnHp.isEnabled = gold >= upHpCost
        btnLvl.isEnabled = gold >= upLvlCost
        btnAtk.text = "Melhorar ATK ($upAtkCost)"
        btnHp.text = "Melhorar HP ($upHpCost)"
        btnLvl.text = "Subir nível ($upLvlCost)"
    }

    private fun tick() {
        monHp -= atk
        if (monHp <= 0) {
            val i = monIndex % monImages.size
            gold += monGolds[i]
            log("Derrotou " + monNames[i] + " (+" + monGolds[i] + " ouro)")
            // drop every 5th monster
            if ((monIndex + 1) % 5 == 0) {
                dropLoot()
            }
            monIndex++
            spawnMonster()
        }
        val dmg = (monMaxHp * 0.001).toInt().coerceAtLeast(1)
        hp -= dmg
        if (hp <= 0) {
            hp = maxHp
            gold = (gold - 5).coerceAtLeast(0)
            log("Derrotado! Reviveu (perdeu 5 ouro)")
        }
        updateUI()
    }

    private fun dropLoot() {
        val candidates = ShopCatalog.items.filter { it.minLevel <= level }
        if (candidates.isEmpty()) return
        val it = candidates.random()
        inventory.add(it.id)
        log("Drop: ${it.name} (${it.rarity})")
        save()
    }

    // ---------- Shop ----------
    private fun showShop() {
        val scroll = ScrollView(this)
        val container = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; setPadding(16,16,16,16) }
        scroll.addView(container)
        val buyable = ShopCatalog.items.filter { !it.dropOnly }
        for (it in buyable) {
            val row = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL; setPadding(0,8,0,8) }
            val txt = TextView(this).apply { text = "${it.name} ${itemStatsText(it)} - ${it.cost} ouro (Nv ${it.minLevel})"; layoutParams = LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f) }
            val btn = Button(this).apply { text = "Comprar" }
            btn.isEnabled = gold >= it.cost && level >= it.minLevel && !inventory.contains(it.id) && !equipped.containsValue(it.id)
            btn.setOnClickListener {
                if (gold >= it.cost && level >= it.minLevel) {
                    gold -= it.cost
                    inventory.add(it.id)
                    log("Comprou ${it.name}")
                    updateUI()
                    save()
                }
            }
            row.addView(txt); row.addView(btn)
            container.addView(row)
        }
        AlertDialog.Builder(this)
            .setTitle("Loja")
            .setView(scroll)
            .setPositiveButton("Fechar", null)
            .show()
    }

    // ---------- Inventory ----------
    private fun showInventory() {
        val scroll = ScrollView(this)
        val container = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; setPadding(16,16,16,16) }
        scroll.addView(container)
        if (inventory.isEmpty() && equipped.isEmpty()) {
            container.addView(TextView(this).apply { text = "Mochila vazia" })
        }
        // equipped first
        for ((slot, id) in equipped) {
            val it = ShopCatalog.items.find { it.id == id } ?: continue
            val row = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL; setPadding(0,8,0,8) }
            val txt = TextView(this).apply { text = "[Equipado] ${it.name}${itemStatsText(it)}"; layoutParams = LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f) }
            val btn = Button(this).apply { text = "Desequipar" }
            btn.setOnClickListener {
                equipped.remove(slot)
                inventory.add(id)
                heroStats()
                log("Desequipou ${it.name}")
                updateUI(); save()
            }
            row.addView(txt); row.addView(btn)
            container.addView(row)
        }
        for (id in inventory.toList()) {
            val it = ShopCatalog.items.find { it.id == id } ?: continue
            val row = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL; setPadding(0,8,0,8) }
            val txt = TextView(this).apply { text = "${it.name}${itemStatsText(it)} (${it.rarity})"; layoutParams = LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f) }
            val btn = Button(this).apply {
                text = if (it.consumable) "Usar" else "Equipar"
            }
            btn.setOnClickListener {
                if (it.consumable) {
                    useConsumable(id)
                } else {
                    val key = it.slotKey
                    if (key.isEmpty()) return@setOnClickListener
                    if (equipped.containsKey(key)) {
                        val oldId = equipped[key]!!
                        inventory.add(oldId)
                    }
                    equipped[key] = id
                    inventory.remove(id)
                    heroStats()
                    log("Equipou ${it.name}")
                    updateUI(); save()
                }
            }
            row.addView(txt); row.addView(btn)
            container.addView(row)
        }
        AlertDialog.Builder(this)
            .setTitle("Mochila")
            .setView(scroll)
            .setPositiveButton("Fechar", null)
            .show()
    }

    private fun useConsumable(id: String) {
        val it = ShopCatalog.items.find { it.id == id } ?: return
        if (it.stats.containsKey("heal")) hp = (hp + it.stats["heal"]!!).coerceAtMost(maxHp)
        if (it.stats.containsKey("atk")) atk += it.stats["atk"]!!
        if (it.stats.containsKey("def")) maxHp += it.stats["def"]!!
        if (it.stats.containsKey("hp")) maxHp += it.stats["hp"]!!
        inventory.remove(id)
        log("Usou ${it.name}")
        updateUI(); save()
    }

    // ---------- Save / Load ----------
    private fun save() {
        val p = getSharedPreferences("game", MODE_PRIVATE)
        val inv = JSONArray(inventory)
        val eq = JSONObject()
        for ((k, v) in equipped) eq.put(k, v)
        p.edit()
            .putInt("level", level).putInt("atk", atk).putInt("maxHp", maxHp)
            .putInt("gold", gold).putInt("monIndex", monIndex)
            .putInt("upAtkCost", upAtkCost).putInt("upHpCost", upHpCost).putInt("upLvlCost", upLvlCost)
            .putString("inventory", inv.toString())
            .putString("equipped", eq.toString())
            .apply()
    }

    private fun loadSave() {
        val p = getSharedPreferences("game", MODE_PRIVATE)
        level = p.getInt("level", 1)
        atk = p.getInt("atk", 10)
        maxHp = p.getInt("maxHp", 100)
        gold = p.getInt("gold", 0)
        monIndex = p.getInt("monIndex", 0)
        upAtkCost = p.getInt("upAtkCost", 10)
        upHpCost = p.getInt("upHpCost", 10)
        upLvlCost = p.getInt("upLvlCost", 50)
        val invStr = p.getString("inventory", "[]") ?: "[]"
        val invArr = JSONArray(invStr)
        inventory.clear()
        for (i in 0 until invArr.length()) inventory.add(invArr.getString(i))
        val eqStr = p.getString("equipped", "{}") ?: "{}"
        val eqObj = JSONObject(eqStr)
        equipped.clear()
        val keys = eqObj.keys()
        while (keys.hasNext()) {
            val k = keys.next()
            equipped[k] = eqObj.getString(k)
        }
    }

    override fun onDestroy() {
        super.onDestroy()
        handler.removeCallbacks(tickRunnable)
        save()
    }
}
