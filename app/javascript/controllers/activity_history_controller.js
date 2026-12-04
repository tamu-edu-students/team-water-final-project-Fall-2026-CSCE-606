import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "search",
    "category",
    "list",
    "status",
    "loadMore"
  ]

  static values = {
    url: String
  }

  connect() {
    this.page = 1
    this.requestId = 0
    this.searchTimer = null
    this.abortController = null
  }

  disconnect() {
    clearTimeout(this.searchTimer)
    this.abortController?.abort()
  }

  open() {
    this.searchTarget.value = ""
    this.categoryTarget.value = ""

    if (!this.element.open) {
      this.element.showModal()
    }

    this.refresh()
  }

  close() {
    this.element.close()
  }

  cancelRequests() {
    clearTimeout(this.searchTimer)
    this.requestId += 1
    this.abortController?.abort()
  }

  search() {
    clearTimeout(this.searchTimer)

    this.searchTimer = setTimeout(() => {
      this.refresh()
    }, 250)
  }

  refresh() {
    clearTimeout(this.searchTimer)
    this.page = 1
    this.load(false, 1)
  }

  loadMore() {
    this.load(true, this.page + 1)
  }

  async load(append = false, page = 1) {
    const requestId = ++this.requestId

    this.abortController?.abort()
    this.abortController = new AbortController()

    this.loadMoreTarget.disabled = true
    this.loadMoreTarget.hidden = true
    this.statusTarget.textContent = "Loading activities..."

    if (!append) {
      this.listTarget.replaceChildren()
    }

    const url = new URL(this.urlValue, window.location.origin)

    url.searchParams.set("page", page)
    url.searchParams.set("category", this.categoryTarget.value)
    url.searchParams.set("search", this.searchTarget.value.trim())

    try {
      const response = await fetch(url, {
        credentials: "same-origin",
        headers: {
          Accept: "application/json"
        },
        signal: this.abortController.signal
      })

      if (!response.ok || response.redirected) {
        throw new Error("Unable to load activity history")
      }

      const data = await response.json()

      if (requestId !== this.requestId) return

      this.page = page

      if (data.activities.length === 0 && !append) {
        this.showEmpty()
      } else {
        data.activities.forEach(activity => {
          this.listTarget.appendChild(this.buildActivity(activity))
        })
      }

      this.statusTarget.textContent =
        `${data.total} ${data.total === 1 ? "activity" : "activities"} found`

      this.loadMoreTarget.hidden = !data.has_more

    } catch (error) {
      if (error.name === "AbortError") return
      if (requestId !== this.requestId) return

      this.statusTarget.textContent =
        "Unable to load activities. Please try again."

      if (append) {
        this.loadMoreTarget.hidden = false
      }

    } finally {
      if (requestId === this.requestId) {
        this.loadMoreTarget.disabled = false
      }
    }
  }

  buildActivity(activity) {
    const row = document.createElement("article")
    row.className = "activity-history-row"

    const icon = document.createElement("div")
    icon.className = "activity-history-icon"
    icon.setAttribute("aria-hidden", "true")

    const icons = {
      chores: "📋",
      expenses: "💳",
      inventory: "📦",
      rules: "⚖️",
      membership: "👥",
      household: "🏠"
    }

    icon.textContent = icons[activity.category] || "🕒"

    const content = document.createElement("div")
    content.className = "activity-history-row-content"

    const actor = document.createElement("strong")
    actor.textContent = activity.actor_name

    const description = document.createElement("p")
    description.textContent = activity.description

    const timestamp = document.createElement("small")

    timestamp.textContent = new Date(activity.timestamp).toLocaleString(
      undefined,
      {
        month: "short",
        day: "numeric",
        year: "numeric",
        hour: "numeric",
        minute: "2-digit"
      }
    )

    const category = document.createElement("span")
    category.className = "activity-history-category"
    category.textContent = activity.category

    content.append(actor, description, timestamp)
    row.append(icon, content, category)

    return row
  }

  showEmpty() {
    const empty = document.createElement("div")
    empty.className = "activity-history-empty"

    const heading = document.createElement("h4")
    heading.textContent = "No activities found"

    const description = document.createElement("p")
    description.textContent =
      "New household activities will appear here. Try changing your search or category."

    empty.append(heading, description)

    this.listTarget.replaceChildren(empty)
  }
}
