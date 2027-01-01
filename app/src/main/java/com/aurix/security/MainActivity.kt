package com.aurix.security

import android.app.Activity
import android.os.Bundle
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.view.Gravity
import android.view.View
import android.widget.*

class MainActivity : Activity() {
    private val bg = Color.rgb(5, 5, 6)
    private val panel = Color.rgb(13, 13, 15)
    private val line = Color.rgb(55, 55, 59)
    private val white = Color.rgb(245, 245, 245)
    private val muted = Color.rgb(158, 158, 164)
    private val green = Color.rgb(80, 210, 135)
    private lateinit var root: LinearLayout
    private lateinit var content: LinearLayout
    private lateinit var nav: LinearLayout
    private var current = "Главная"

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.statusBarColor = bg
        window.navigationBarColor = bg
        window.decorView.systemUiVisibility = View.SYSTEM_UI_FLAG_LOW_PROFILE
        root = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; setBackgroundColor(bg) }
        setContentView(root)
        buildShell()
        showPage("Главная")
    }

    private fun buildShell() {
        val top = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(dp(20), dp(12), dp(20), dp(10))
        }
        val menu = label("☰", 27, white, true).apply { setOnClickListener { showPage("Главная") } }
        top.addView(menu, LinearLayout.LayoutParams(dp(42), dp(48)))
        val brand = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; gravity = Gravity.CENTER }
        brand.addView(label("AURIX", 27, white, true))
        brand.addView(label("S E C U R I T Y", 10, muted, true))
        top.addView(brand, LinearLayout.LayoutParams(0, dp(54), 1f))
        top.addView(label("⚙", 25, white, true).apply { gravity = Gravity.CENTER; setOnClickListener { showPage("Настройки") } }, LinearLayout.LayoutParams(dp(42), dp(48)))
        root.addView(top)
        val divider = View(this).apply { setBackgroundColor(Color.rgb(28,28,30)) }
        root.addView(divider, LinearLayout.LayoutParams(-1, dp(1)))
        content = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; setPadding(dp(18), dp(14), dp(18), dp(12)) }
        val scroll = ScrollView(this).apply { isFillViewport = true; addView(content) }
        root.addView(scroll, LinearLayout.LayoutParams(-1, 0, 1f))
        nav = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER
            setPadding(dp(5), dp(7), dp(5), dp(7))
            background = rounded(panel, 22, line, 1)
        }
        val navItems = listOf("⌂" to "Главная", "⬡" to "Защита", "▥" to "Отчёты", "ⓘ" to "О проекте")
        navItems.forEach { (icon, name) ->
            val item = LinearLayout(this).apply {
                orientation = LinearLayout.VERTICAL; gravity = Gravity.CENTER
                setPadding(dp(4), dp(7), dp(4), dp(7))
                setOnClickListener { showPage(name) }
            }
            item.addView(label(icon, 22, white, true))
            item.addView(label(name, 10, if (name == current) white else muted, true))
            nav.addView(item, LinearLayout.LayoutParams(0, -2, 1f))
        }
        root.addView(nav, LinearLayout.LayoutParams(-1, -2).apply { setMargins(dp(10), dp(4), dp(10), dp(8)) })
    }

    private fun showPage(page: String) {
        current = page
        content.removeAllViews()
        when (page) {
            "Главная" -> home()
            "Защита" -> protection()
            "AI Команда" -> agents()
            "Отчёты" -> reports()
            "О проекте" -> about()
            "Настройки" -> settings()
            "Анализ" -> analysis()
            "Инструменты" -> toolsPage()
            "Файлы" -> filesPage()
            else -> home()
        }
        nav.removeAllViews()
        listOf("⌂" to "Главная", "⬡" to "Защита", "▥" to "Отчёты", "ⓘ" to "О проекте").forEach { (icon, name) ->
            val item = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; gravity = Gravity.CENTER; setPadding(dp(4), dp(7), dp(4), dp(7)); setOnClickListener { showPage(name) } }
            item.addView(label(icon, 22, if (name == page) white else muted, true))
            item.addView(label(name, 10, if (name == page) white else muted, true))
            nav.addView(item, LinearLayout.LayoutParams(0, -2, 1f))
        }
    }

    private fun home() {
        content.addView(label("AURIX SECURITY", 13, muted, true).apply { gravity = Gravity.CENTER; letterSpacing = .18f })
        content.addView(label("◈", 82, white, true).apply { gravity = Gravity.CENTER; setPadding(0, dp(12), 0, dp(4)) })
        card {
            row {
                addView(label("✓", 43, white, true), LinearLayout.LayoutParams(dp(70), dp(65)))
                column {
                    addView(label("Система защищена", 20, white, true))
                    addView(label("Мониторинг готов к работе", 13, muted))
                }
            }
            addView(label("Защита работает в фоновом режиме", 12, muted).apply { setPadding(dp(8), dp(12), 0, 0) })
        }
        spacer(14)
        actionButton("⌕    БЫСТРАЯ ПРОВЕРКА") { toast("Проверка пока доступна в демонстрационном режиме") }
        spacer(14)
        card {
            addView(label("АВТОМАТИЧЕСКАЯ ЗАЩИТА", 15, white, true))
            addView(label("Мониторинг доступных системных событий, проверка объектов и предупреждение о потенциальных угрозах.", 13, muted).apply { setPadding(0, dp(8), 0, 0) })
            listOf("Блокировка известных опасных адресов", "Проверка приложений и файлов", "Фильтрация подозрительных ссылок", "Контроль доступных сетевых событий").forEach { bullet(it) }
        }
        spacer(12)
        val grid = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }
        val rows = listOf(listOf("♙" to "AI Команда", "▥" to "Анализ"), listOf("⚒" to "Инструменты", "▣" to "Файлы"), listOf("◎" to "Угроз сегодня: 0", "◌" to "Статус системы"))
        rows.forEach { pair ->
            val r = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
            pair.forEach { (ic, title) ->
                val c = cardView()
                c.orientation = LinearLayout.VERTICAL
                c.addView(label(ic, 25, white, true))
                c.addView(label(title, 13, white, true).apply { setPadding(0, dp(5), 0, 0) })
                c.setOnClickListener { showPage(if (title.startsWith("Угроз")) "Отчёты" else title) }
                r.addView(c, LinearLayout.LayoutParams(0, dp(90), 1f).apply { setMargins(dp(3), dp(3), dp(3), dp(3)) })
            }
            grid.addView(r)
        }
        content.addView(grid)
    }

    private fun protection() {
        heading("Защита", "Параметры автоматической защиты")
        card {
            addView(label("АВТОМАТИЧЕСКАЯ ЗАЩИТА", 16, white, true))
            addView(label("Функции защиты отображаются как описание. Реальные действия включаются только при наличии системных разрешений.", 13, muted))
            listOf("Проверка приложений", "Анализ файлов по запросу", "Предупреждение о вредоносных ссылках", "Сетевой мониторинг", "Фильтрация доступного контента").forEach { bullet(it) }
        }
        card { addView(label("Разрешения Android", 16, white, true)); addView(label("Для проверки установленных приложений, файлов и фоновой работы потребуются отдельные разрешения Android. Приложение не удаляет объекты без подтверждения.", 13, muted)) }
    }

    private fun agents() {
        heading("AI Команда", "Роли и обязанности агентов")
        val data = listOf("TITAN" to "Главный координатор. Формирует план и распределяет задачи.", "SENTINEL" to "Анализирует потенциальные угрозы и события безопасности.", "SCANNER" to "Проверяет доступные файлы, приложения и конфигурации.", "ANALYST" to "Сопоставляет результаты и готовит отчёты.", "CODEX" to "Предлагает исправления кода и безопасные настройки.", "GUARDIAN" to "Проверяет результаты остальных агентов и соблюдение правил.")
        data.forEach { (name, desc) -> card { addView(label(name, 16, white, true)); addView(label(desc, 13, muted).apply { setPadding(0, dp(5), 0, 0) }) } }
        addView(label("Подключение ИИ-моделей будет добавлено отдельным этапом.", 12, muted))
    }

    private fun reports() { heading("Отчёты", "История проверок и событий"); card { addView(label("Пока нет проверок", 18, white, true)); addView(label("Запусти проверку, чтобы здесь появились результаты.", 13, muted)) } }
    private fun analysis() { heading("Анализ", "Диагностика системы"); card { addView(label("Обзор устройства", 17, white, true)); addView(label("Версия приложения: 1.0.0\nРежим: интерфейсная сборка\nСканирование: ещё не подключено", 13, muted)) } }
    private fun toolsPage() { heading("Инструменты", "Служебные функции"); listOf("Проверка ссылки", "Информация о приложении", "Проверка доступных разрешений").forEach { t -> card { addView(label(t, 15, white, true)); addView(label("Функция будет подключена в следующем этапе.", 12, muted)) } } }
    private fun filesPage() { heading("Файлы", "Проверка выбранных файлов"); card { addView(label("Выбор файла", 17, white, true)); actionButton("ВЫБРАТЬ ФАЙЛ") { toast("Выбор файлов будет подключён следующим этапом") } } }
    private fun settings() { heading("Настройки", "Параметры приложения"); card { addView(label("AURIX SECURITY", 17, white, true)); addView(label("Тема: чёрно-белая\nЯзык: русский\nВерсия: 1.0.0", 13, muted)) } }
    private fun about() { heading("О проекте", "AURIX SECURITY"); card { addView(label("AURIX", 28, white, true)); addView(label("Мобильная панель управления безопасностью и командой ИИ.", 14, muted)); addView(label("Версия 1.0.0 • Android", 12, muted)) } }

    private fun heading(title: String, subtitle: String) {
        content.addView(label(title, 27, white, true))
        content.addView(label(subtitle, 13, muted).apply { setPadding(0, dp(3), 0, dp(14)) })
    }
    private fun LinearLayout.bullet(text: String) {
        val r = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER_VERTICAL; setPadding(0, dp(6), 0, 0) }
        r.addView(label("•", 19, white, true), LinearLayout.LayoutParams(dp(25), -2))
        r.addView(label(text, 13, muted))
        addViewToCurrent(r)
    }
    private fun addViewToCurrent(v: View) { (v.parent as? android.view.ViewGroup)?.removeView(v); content.addView(v) }
    private fun card(block: LinearLayout.() -> Unit) {
        val c = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; setPadding(dp(17), dp(16), dp(17), dp(16)); background = rounded(panel, 22, line, 1); block() }
        content.addView(c, LinearLayout.LayoutParams(-1, -2).apply { bottomMargin = dp(12) })
    }
    private fun cardView() = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; gravity = Gravity.CENTER_VERTICAL; setPadding(dp(13), dp(12), dp(10), dp(12)); background = rounded(panel, 18, line, 1) }
    private fun LinearLayout.row(block: LinearLayout.() -> Unit) { val r = LinearLayout(this@MainActivity).apply { orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER_VERTICAL; block() }; addView(r) }
    private fun LinearLayout.column(block: LinearLayout.() -> Unit) { val c = LinearLayout(this@MainActivity).apply { orientation = LinearLayout.VERTICAL; gravity = Gravity.CENTER_VERTICAL; block() }; addView(c, LinearLayout.LayoutParams(0, -2, 1f)) }
    private fun actionButton(text: String, action: () -> Unit) {
        val b = TextView(this).apply { this.text = text; textSize = 17f; typeface = Typeface.DEFAULT_BOLD; setTextColor(bg); gravity = Gravity.CENTER; setPadding(dp(12), dp(17), dp(12), dp(17)); background = rounded(white, 18, white, 1); setOnClickListener { action() } }
        content.addView(b, LinearLayout.LayoutParams(-1, -2).apply { bottomMargin = dp(10) })
    }
    private fun spacer(h: Int) { content.addView(View(this), LinearLayout.LayoutParams(1, dp(h))) }
    private fun label(text: String, size: Int, color: Int, bold: Boolean = false) = TextView(this).apply {
        this.text = text; textSize = size.toFloat(); setTextColor(color); if (bold) typeface = Typeface.DEFAULT_BOLD
        gravity = Gravity.CENTER_VERTICAL; includeFontPadding = true
    }
    private fun rounded(color: Int, radius: Int, stroke: Int, width: Int) = GradientDrawable().apply {
        setColor(color); cornerRadius = dp(radius).toFloat(); setStroke(dp(width), stroke)
    }
    private fun dp(v: Int) = (v * resources.displayMetrics.density).toInt()
    private fun toast(msg: String) = Toast.makeText(this, msg, Toast.LENGTH_LONG).show()
}
