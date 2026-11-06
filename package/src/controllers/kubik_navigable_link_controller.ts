import { Controller } from "@hotwired/stimulus"

type NavRef = Record<string, unknown>

type SearchResult = {
  id: string
  label: string
  subtitle?: string
  href?: string
  ref: NavRef
}

type SearchGroup = {
  key: string
  label: string
  results: SearchResult[]
}

export default class extends Controller {
  static targets = [
    "mode",
    "filter",
    "query",
    "resultsPanel",
    "hrefManual",
    "hrefSystem",
    "value",
    "summary",
    "summaryText",
    "editor",
    "manualUrl",
    "text",
    "linkStyle",
    "linkTarget",
    "linkRel",
    "systemUrlRow",
    "urlEdit",
    "urlCancel",
    "urlApprove",
  ]

  static values = {
    searchUrl: String,
    filterOptions: { type: Array, default: [] },
    editing: { type: Boolean, default: false },
    selectedLabel: String,
  }

  declare modeTarget: HTMLSelectElement
  declare hasModeTarget: boolean
  declare filterTarget: HTMLSelectElement
  declare hasFilterTarget: boolean
  declare queryTarget: HTMLInputElement
  declare hasQueryTarget: boolean
  declare resultsPanelTarget: HTMLElement
  declare hasResultsPanelTarget: boolean
  declare hrefManualTarget: HTMLInputElement
  declare hasHrefManualTarget: boolean
  declare hrefSystemTarget: HTMLInputElement
  declare hasHrefSystemTarget: boolean
  declare valueTarget: HTMLInputElement
  declare hasValueTarget: boolean
  declare summaryTarget: HTMLElement
  declare hasSummaryTarget: boolean
  declare summaryTextTarget: HTMLElement
  declare hasSummaryTextTarget: boolean
  declare editorTarget: HTMLElement
  declare hasEditorTarget: boolean
  declare manualUrlTarget: HTMLElement
  declare hasManualUrlTarget: boolean
  declare systemUrlRowTarget: HTMLElement
  declare hasSystemUrlRowTarget: boolean
  declare urlEditTarget: HTMLButtonElement
  declare hasUrlEditTarget: boolean
  declare urlCancelTarget: HTMLButtonElement
  declare hasUrlCancelTarget: boolean
  declare urlApproveTarget: HTMLButtonElement
  declare hasUrlApproveTarget: boolean
  declare hasTextTarget: boolean
  declare textTarget: HTMLInputElement
  declare hasLinkTargetTarget: boolean
  declare linkTargetTarget: HTMLSelectElement
  declare hasLinkRelTarget: boolean
  declare linkRelTarget: HTMLSelectElement
  declare hasLinkStyleTarget: boolean
  declare linkStyleTarget: HTMLSelectElement
  declare searchUrlValue: string
  declare filterOptionsValue: { key: string; label: string }[]
  declare editingValue: boolean
  declare selectedLabelValue: string

  private searchTimer: number | null = null
  private activeIndex = -1
  private flatResults: SearchResult[] = []
  private selectedRef: NavRef | null = null
  private systemUrlSnapshot = ""
  private urlEditing = false

  connect() {
    this.hydrateFromValue()
    this.modeChange()
    if (this.hasValue && this.currentValue && !this.editingValue) {
      this.showSummary()
    } else {
      this.showEditor()
    }
  }

  hydrateFromValue() {
    const cur = this.currentValue
    if (!cur) return

    if (cur.kind === "url" || (!cur.kind && cur.href)) {
      if (this.hasModeTarget) this.modeTarget.value = "manual"
      const href = String(cur.href || "")
      if (this.hasHrefManualTarget) this.hrefManualTarget.value = href
    } else {
      if (this.hasModeTarget) this.modeTarget.value = "system"
      this.selectedRef = { ...cur }
      delete this.selectedRef.text
      delete this.selectedRef.target
      delete this.selectedRef.rel
      delete this.selectedRef.style
      delete this.selectedRef.resolved_href
      delete this.selectedRef.resolved_at
      const href = String(cur.resolved_href || "")
      if (this.hasHrefSystemTarget && href) this.hrefSystemTarget.value = href
    }
    if (this.hasTextTarget && cur.text != null) this.textTarget.value = String(cur.text)
    if (this.hasLinkTargetTarget && cur.target != null) this.linkTargetTarget.value = String(cur.target)
    if (this.hasLinkRelTarget && cur.rel != null) this.linkRelTarget.value = String(cur.rel)
    if (this.hasLinkStyleTarget) this.linkStyleTarget.value = cur.style != null ? String(cur.style) : ""
  }

  modeChange() {
    const manual = this.isManualMode()
    this.resetUrlEditUi()

    this.element.querySelectorAll(".kubik-navigable-link__system-control").forEach((el) => {
      el.classList.toggle("kubik-navigable-link__system-control--hidden", manual)
    })
    if (this.hasManualUrlTarget) {
      this.manualUrlTarget.classList.toggle("kubik-navigable-link__manual-url--hidden", !manual)
    }
    if (this.hasSystemUrlRowTarget) {
      this.systemUrlRowTarget.classList.toggle("kubik-navigable-link__system-url-row--hidden", manual)
    }
    if (this.hasQueryTarget) {
      this.queryTarget.disabled = manual
    }
    if (this.hasFilterTarget) {
      this.filterTarget.disabled = manual
    }
    if (this.hasHrefManualTarget) {
      this.hrefManualTarget.disabled = !manual
      this.hrefManualTarget.readOnly = !manual
    }
    if (this.hasHrefSystemTarget && !this.urlEditing) {
      this.hrefSystemTarget.readOnly = true
      this.hrefSystemTarget.setAttribute("readonly", "readonly")
      this.hrefSystemTarget.tabIndex = -1
    }

    this.syncHidden()
  }

  filterChange() {
    this.fetchResults(this.queryTarget?.value || "")
  }

  queryFocus() {
    this.fetchResults(this.queryTarget?.value || "", { recent: true })
    this.openResultsPanel()
  }

  queryInput() {
    if (this.searchTimer) window.clearTimeout(this.searchTimer)
    this.searchTimer = window.setTimeout(() => {
      this.fetchResults(this.queryTarget.value)
    }, 250)
  }

  queryKeydown(event: KeyboardEvent) {
    if (!this.resultsPanelTarget || this.resultsPanelTarget.hidden) return

    if (event.key === "ArrowDown") {
      event.preventDefault()
      this.activeIndex = Math.min(this.activeIndex + 1, this.flatResults.length - 1)
      this.highlightActive()
    } else if (event.key === "ArrowUp") {
      event.preventDefault()
      this.activeIndex = Math.max(this.activeIndex - 1, 0)
      this.highlightActive()
    } else if (event.key === "Enter") {
      event.preventDefault()
      if (this.activeIndex >= 0 && this.flatResults[this.activeIndex]) {
        this.selectResult(this.flatResults[this.activeIndex])
      }
    } else if (event.key === "Escape") {
      this.closeResultsPanel()
    }
  }

  resultClick(event: Event) {
    const button = (event.target as HTMLElement).closest("[data-result-id]")
    if (!button) return
    const id = button.getAttribute("data-result-id")
    const result = this.flatResults.find((r) => r.id === id)
    if (result) this.selectResult(result)
  }

  selectResult(result: SearchResult) {
    this.selectedLabelValue = result.label
    if (this.hasQueryTarget) {
      this.queryTarget.value = result.label
    }
    if (this.hasHrefSystemTarget && result.href) {
      this.hrefSystemTarget.value = result.href
    }
    this.selectedRef = result.ref
    this.closeResultsPanel()
    this.syncHidden()
    this.commitEditor()
  }

  startUrlEdit() {
    if (!this.hasHrefSystemTarget || this.isManualMode()) return
    this.systemUrlSnapshot = this.hrefSystemTarget.value
    this.urlEditing = true
    this.hrefSystemTarget.readOnly = false
    this.hrefSystemTarget.removeAttribute("readonly")
    this.hrefSystemTarget.tabIndex = 0
    this.hrefSystemTarget.classList.remove("kubik-navigable-link__href--locked")
    this.hrefSystemTarget.focus()
    this.setUrlActionVisibility({ edit: false, cancel: true, approve: true })
  }

  cancelUrlEdit() {
    if (!this.hasHrefSystemTarget) return
    this.hrefSystemTarget.value = this.systemUrlSnapshot
    this.resetUrlEditUi()
  }

  approveUrlEdit() {
    if (!this.hasHrefSystemTarget) return
    const href = this.hrefSystemTarget.value.trim()
    if (this.hasHrefManualTarget) this.hrefManualTarget.value = href
    if (this.hasModeTarget) this.modeTarget.value = "manual"
    this.selectedRef = null
    this.resetUrlEditUi()
    this.modeChange()
    this.syncHidden()
    this.commitEditor()
  }

  resetUrlEditUi() {
    this.urlEditing = false
    if (this.hasHrefSystemTarget) {
      this.hrefSystemTarget.readOnly = true
      this.hrefSystemTarget.setAttribute("readonly", "readonly")
      this.hrefSystemTarget.tabIndex = -1
      this.hrefSystemTarget.classList.add("kubik-navigable-link__href--locked")
    }
    this.setUrlActionVisibility({ edit: !this.isManualMode(), cancel: false, approve: false })
  }

  setUrlActionVisibility({ edit, cancel, approve }: { edit: boolean; cancel: boolean; approve: boolean }) {
    if (this.hasUrlEditTarget) this.urlEditTarget.hidden = !edit
    if (this.hasUrlCancelTarget) this.urlCancelTarget.hidden = !cancel
    if (this.hasUrlApproveTarget) this.urlApproveTarget.hidden = !approve
  }

  hrefInput() {
    if (this.isManualMode()) {
      this.syncHidden()
    }
  }

  manualHrefBlur() {
    if (!this.isManualMode()) return
    this.syncHidden()
  }

  editLink() {
    this.editingValue = true
    this.showEditor()
    if (!this.isManualMode() && this.queryTarget?.value === "") {
      this.fetchResults("", { recent: true })
    }
  }

  commitEditor() {
    this.syncHidden()
    this.editingValue = false
    this.showSummary()
  }

  syncHidden() {
    if (!this.hasValueTarget) return

    const payload: NavRef = {}
    if (this.isManualMode()) {
      payload.kind = "url"
      payload.href = this.hasHrefManualTarget ? this.hrefManualTarget.value.trim() : null
    } else if (this.selectedRef) {
      Object.assign(payload, this.selectedRef)
    } else {
      const existing = this.currentValue
      if (existing) Object.assign(payload, existing)
    }

    if (this.hasTextTarget && this.textTarget.value.trim() !== "") {
      payload.text = this.textTarget.value.trim()
    }
    if (this.hasLinkTargetTarget && this.linkTargetTarget.value.trim() !== "") {
      payload.target = this.linkTargetTarget.value.trim()
    }
    if (this.hasLinkRelTarget && this.linkRelTarget.value.trim() !== "") {
      payload.rel = this.linkRelTarget.value.trim()
    }
    if (this.hasLinkStyleTarget && this.linkStyleTarget.value.trim() !== "") {
      payload.style = this.linkStyleTarget.value.trim()
    }

    const href = this.activeHrefValue()
    if (href && payload.kind !== "url") {
      payload.resolved_href = href
      payload.resolved_at = new Date().toISOString()
    }

    const existing = this.currentValue
    if (existing?.resolved_href && !payload.resolved_href && payload.kind !== "url") {
      payload.resolved_href = existing.resolved_href
    }
    if (existing?.resolved_at && !payload.resolved_at && payload.kind !== "url") {
      payload.resolved_at = existing.resolved_at
    }

    this.valueTarget.value = JSON.stringify(payload)
    this.valueTarget.dispatchEvent(new Event("input", { bubbles: true }))
  }

  activeHrefValue() {
    if (this.isManualMode()) {
      return this.hasHrefManualTarget ? this.hrefManualTarget.value.trim() : ""
    }
    return this.hasHrefSystemTarget ? this.hrefSystemTarget.value.trim() : ""
  }

  fetchResults(query: string, { recent = false } = {}) {
    if (!this.searchUrlValue || this.isManualMode()) return

    const filter = this.hasFilterTarget ? this.filterTarget.value : "all"
    const params = new URLSearchParams()
    params.set("filter", filter)
    params.set("kubik_navigable_scope", "published")
    if (recent && !query.trim()) {
      params.set("recent", "1")
    } else {
      params.set("q", query.trim())
    }

    fetch(`${this.searchUrlValue}?${params.toString()}`, {
      credentials: "same-origin",
      headers: {
        Accept: "application/json",
        "X-Requested-With": "XMLHttpRequest",
      },
    })
      .then((res) => {
        if (!res.ok) throw new Error(`search_navigable ${res.status}`)
        return res.json()
      })
      .then((data: { groups: SearchGroup[] }) => {
        this.renderResults(data.groups || [])
      })
      .catch(() => {
        this.renderResults([])
      })
  }

  renderResults(groups: SearchGroup[]) {
    if (!this.hasResultsPanelTarget) return

    this.flatResults = []
    this.activeIndex = -1
    const html: string[] = []

    groups.forEach((group) => {
      if (!group.results?.length) return
      html.push(`<div class="kubik-navigable-link__group" role="group" aria-label="${this.escape(group.label)}">`)
      html.push(`<div class="kubik-navigable-link__group-label">${this.escape(group.label)}</div>`)
      group.results.forEach((result) => {
        this.flatResults.push(result)
        html.push(
          `<button type="button" class="kubik-navigable-link__option" data-result-id="${this.escapeAttr(result.id)}" role="option">` +
            `<span class="kubik-navigable-link__option-label">${this.escape(result.label)}</span>` +
            (result.subtitle
              ? `<span class="kubik-navigable-link__option-sub">${this.escape(result.subtitle)}</span>`
              : "") +
            `</button>`,
        )
      })
      html.push("</div>")
    })

    this.resultsPanelTarget.innerHTML = html.join("")
    this.openResultsPanel()
  }

  highlightActive() {
    this.resultsPanelTarget.querySelectorAll(".kubik-navigable-link__option").forEach((el, index) => {
      el.classList.toggle("kubik-navigable-link__option--active", index === this.activeIndex)
    })
  }

  openResultsPanel() {
    this.resultsPanelTarget.hidden = false
  }

  closeResultsPanel(event?: Event) {
    if (event) {
      const target = event.target as Node
      if (this.element.contains(target)) {
        if (this.hasResultsPanelTarget && this.resultsPanelTarget.contains(target)) return
        if (this.hasQueryTarget && (this.queryTarget === target || this.queryTarget.contains(target))) return
      }
    }
    if (this.hasResultsPanelTarget) {
      this.resultsPanelTarget.hidden = true
    }
  }

  showSummary() {
    if (this.hasSummaryTarget) this.summaryTarget.hidden = false
    if (this.hasEditorTarget) this.editorTarget.hidden = true
    if (this.hasSummaryTextTarget) {
      this.summaryTextTarget.textContent = this.buildSummaryText()
    }
  }

  buildSummaryText() {
    const cur = this.currentValue
    if (!cur) return "No link"
    if (cur.kind === "url") return `URL · ${cur.href || "—"}`
    const href = this.activeHrefValue() || cur.resolved_href || "—"
    if (this.selectedLabelValue) return `System · ${this.selectedLabelValue} → ${href}`
    return `System · ${href}`
  }

  showEditor() {
    if (this.hasSummaryTarget) this.summaryTarget.hidden = true
    if (this.hasEditorTarget) this.editorTarget.hidden = false
  }

  isManualMode() {
    return this.hasModeTarget && this.modeTarget.value === "manual"
  }

  get currentValue(): NavRef | null {
    if (!this.hasValueTarget || !this.valueTarget.value) return null
    try {
      return JSON.parse(this.valueTarget.value) as NavRef
    } catch {
      return null
    }
  }

  escape(text: string) {
    return text
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/"/g, "&quot;")
  }

  escapeAttr(text: string) {
    return text.replace(/"/g, "&quot;")
  }

  get hasValue() {
    return this.hasValueTarget && this.valueTarget.value.trim() !== ""
  }
}
