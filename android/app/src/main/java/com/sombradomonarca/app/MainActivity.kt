package com.sombradomonarca.app

import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.widget.Button
import android.widget.ImageView
import android.widget.ProgressBar
import android.widget.TextView
import androidx.appcompat.app.AppCompatActivity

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

        loadSave()
        heroStats()
        hp = maxHp
        spawnMonster()
        updateUI()

        btnAtk.setOnClickListener { if (gold >= upAtkCost) { gold -= upAtkCost; atk = (atk * 1.2).toInt(); upAtkCost = (upAtkCost * 1.5).toInt(); log("ATK melhorado"); updateUI(); save() } }
        btnHp.setOnClickListener { if (gold >= upHpCost) { gold -= upHpCost; maxHp = (maxHp * 1.2).toInt(); hp = maxHp; upHpCost = (upHpCost * 1.5).toInt(); log("HP melhorado"); updateUI(); save() } }
        btnLvl.setOnClickListener { if (gold >= upLvlCost) { gold -= upLvlCost; level++; heroStats(); hp = maxHp; upLvlCost = upLvlCost * 2; log("Nível $level"); updateUI(); save() } }

        handler.post(tickRunnable)
    }

    private fun heroStats() {
        atk = (10 * Math.pow(1.14, level.toDouble())).toInt()
        maxHp = (100 * Math.pow(1.12, level.toDouble())).toInt()
        if (hp > maxHp) hp = maxHp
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
        heroHpBar.max = maxHp; heroHpBar.progress = hp
        monHpBar.max = monMaxHp; monHpBar.progress = monHp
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
        if (monHp <= 0) return
        monHp -= atk
        if (monHp <= 0) {
            val i = monIndex % monImages.size
            gold += monGolds[i]
            log("Derrotou " + monNames[i] + " (+" + monGolds[i] + " ouro)")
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

    private fun save() {
        val p = getSharedPreferences("game", MODE_PRIVATE)
        p.edit()
            .putInt("level", level).putInt("atk", atk).putInt("maxHp", maxHp)
            .putInt("gold", gold).putInt("monIndex", monIndex)
            .putInt("upAtkCost", upAtkCost).putInt("upHpCost", upHpCost).putInt("upLvlCost", upLvlCost)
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
    }

    override fun onDestroy() {
        super.onDestroy()
        handler.removeCallbacks(tickRunnable)
        save()
    }
}
PY