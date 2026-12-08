require "rails_helper"

RSpec.describe "Household inventory", type: :request do
  let!(:member) { User.create!(name: "Alice", email: "alice@example.com", password: "password123") }
  let!(:outsider) { User.create!(name: "David", email: "david@example.com", password: "password123") }
  let!(:household) do
    Household.create!(name: "Water House", creator: member).tap do |h|
      h.household_memberships.create!(user: member)
    end
  end
  let(:item) { household.inventory_items.create!(room: "kitchen", name: "Plates", quantity: 1) }

  def login_as(user)
    post login_path, params: { email: user.email, password: "password123" }
  end

  def kitchen_path
    household_inventory_items_path(household, room: "kitchen")
  end

  describe "access" do
    it "redirects logged-out users to the login page" do
      get household_inventory_items_path(household)
      expect(response).to redirect_to(login_path)
    end

    it "returns not found for non-members" do
      login_as(outsider)

      get household_inventory_items_path(household)
      expect(response).to have_http_status(:not_found)

      patch adjust_household_inventory_item_path(household, item), params: { delta: 1 }
      expect(response).to have_http_status(:not_found)
      expect(item.reload.quantity).to eq(1)
    end
  end

  describe "GET /households/:household_id/inventory" do
    before { login_as(member) }

    it "shows the room cards and asks to choose a room" do
      get household_inventory_items_path(household)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Living room", "Kitchen", "Bedroom", "Bathroom", "Patio")
      expect(response.body).to include("Choose a room to get started")
    end

    it "lists the default items of the selected room" do
      get kitchen_path

      names = Nokogiri::HTML(response.body).css(".inventory-item-name").map(&:text)
      expect(names).to eq(InventoryItem::DEFAULTS["kitchen"].keys.sort_by(&:downcase))
    end

    it "shows the inline edit form for the chosen item" do
      get household_inventory_items_path(household, room: "kitchen", edit: item.id)
      expect(response.body).to include("edit_item_#{item.id}_name")
    end

    it "links to inventory from the top navigation and marks it active on inventory pages" do
      tab = -> { Nokogiri::HTML(response.body).css(".dashboard-quick-tabs a").find { |a| a.text == "Inventory" } }

      get household_dashboard_path(household)
      expect(tab.call["href"]).to eq(household_inventory_items_path(household))
      expect(tab.call["class"]).not_to include("is-active")

      [ kitchen_path, household_inventory_activities_path(household),
        household_inventory_items_path(household, room: "kitchen", cart: "open") ].each do |path|
        get path
        expect(tab.call["class"]).to include("is-active")
      end

      post household_shopping_items_path(household), params: { room: "kitchen", shopping_item: { name: "", quantity: 1 } }
      expect(tab.call["class"]).to include("is-active")
    end

    it "shows not found when a record is missing outside an item action" do
      allow_any_instance_of(Household).to receive(:ensure_default_inventory!).and_raise(ActiveRecord::RecordNotFound)

      get kitchen_path
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /households/:household_id/inventory" do
    before { login_as(member) }

    it "adds an item to the room with its low-stock threshold" do
      post household_inventory_items_path(household),
           params: { inventory_item: { room: "kitchen", name: "Paper towels", quantity: 3, low_stock_threshold: 1 } }

      expect(response).to redirect_to(kitchen_path)
      expect(household.inventory_items.find_by!(name: "Paper towels").slice(:quantity, :low_stock_threshold))
        .to eq("quantity" => 3, "low_stock_threshold" => 1)
    end

    it "adds an owner that shows next to the item, with member names suggested" do
      post household_inventory_items_path(household),
           params: { inventory_item: { room: "kitchen", name: "Blender", owner: "Alice", quantity: 1 } }
      get kitchen_path

      page = Nokogiri::HTML(response.body)
      blender = page.css(".inventory-item").find { |row| row.text.include?("Blender") }
      expect(blender.at_css(".inventory-item-owner").text).to eq("Owner: Alice")
      others = page.css(".inventory-item").reject { |row| row == blender }
      expect(others.map { |row| row.at_css(".inventory-item-owner").text }.uniq).to eq([ "Owner: Shared" ])
      expect(page.at_css("#new_item_owner")["list"]).to eq("inventory-owner-names")
      expect(page.css("#inventory-owner-names option").map { |o| o["value"] }).to eq([ "Alice" ])
    end

    it "shows errors for an invalid item" do
      post household_inventory_items_path(household),
           params: { inventory_item: { room: "kitchen", name: "", quantity: -1 } }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Name can&#39;t be blank", "Count must be greater than or equal to 0")
    end

    it "refuses an unknown room" do
      post household_inventory_items_path(household),
           params: { inventory_item: { room: "garage", name: "Car", quantity: 1 } }

      expect(response).to redirect_to(household_inventory_items_path(household))
      expect(flash[:alert]).to eq("Choose a room first.")
    end
  end

  describe "PATCH /households/:household_id/inventory/:id" do
    before { login_as(member) }

    it "updates the name, count, and threshold but not the room" do
      patch household_inventory_item_path(household, item),
            params: { inventory_item: { name: "Bowls", quantity: 4, low_stock_threshold: 2, room: "patio" } }

      expect(response).to redirect_to(kitchen_path)
      expect(item.reload.slice(:name, :quantity, :low_stock_threshold, :room))
        .to eq("name" => "Bowls", "quantity" => 4, "low_stock_threshold" => 2, "room" => "kitchen")
    end

    it "saves a count typed into the stepper" do
      item
      get kitchen_path
      field = Nokogiri::HTML(response.body).at_css("#item-#{item.id} input#count_item_#{item.id}")
      expect(%w[name value min max].map { |attr| field[attr] }).to eq([ "inventory_item[quantity]", "1", "0", "9999" ])

      patch household_inventory_item_path(household, item), params: { inventory_item: { quantity: 50 } }

      expect(response).to redirect_to(kitchen_path)
      expect(item.reload.quantity).to eq(50)
      expect(household.inventory_activities.last.change_lines).to eq([ "Count 1 → 50" ])
    end

    it "changes or clears the owner from the edit form" do
      get household_inventory_items_path(household, room: "kitchen", edit: item.id)
      expect(Nokogiri::HTML(response.body).at_css("#edit_item_#{item.id}_owner")).to be_present

      patch household_inventory_item_path(household, item), params: { inventory_item: { owner: "Bob" } }
      expect(item.reload.owner).to eq("Bob")

      patch household_inventory_item_path(household, item), params: { inventory_item: { owner: "" } }
      expect(item.reload.owner).to be_nil
    end

    it "keeps the edit form open with errors" do
      household.inventory_items.create!(room: "kitchen", name: "Cups", quantity: 1)
      patch household_inventory_item_path(household, item), params: { inventory_item: { name: "cups" } }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Name already exists in this room")
      expect(item.reload.name).to eq("Plates")
    end
  end

  describe "PATCH /households/:household_id/inventory/:id/adjust" do
    before { login_as(member) }

    it "changes the count by one and never goes below zero" do
      patch adjust_household_inventory_item_path(household, item), params: { delta: 1 }
      expect(item.reload.quantity).to eq(2)

      3.times { patch adjust_household_inventory_item_path(household, item), params: { delta: -1 } }
      expect(item.reload.quantity).to eq(0)
    end

    it "ignores any other change" do
      patch adjust_household_inventory_item_path(household, item), params: { delta: 50 }

      expect(flash[:alert]).to eq("Invalid count change.")
      expect(item.reload.quantity).to eq(1)
    end
  end

  describe "DELETE /households/:household_id/inventory/:id" do
    before { login_as(member) }

    it "removes the item" do
      delete household_inventory_item_path(household, item)

      expect(response).to redirect_to(kitchen_path)
      expect(InventoryItem.exists?(item.id)).to be false
    end
  end

  describe "household isolation" do
    let!(:other_household) do
      Household.create!(name: "Fire House", creator: member).tap do |h|
        h.household_memberships.create!(user: member)
      end
    end
    let!(:other_item) { other_household.inventory_items.create!(room: "kitchen", name: "Plates", quantity: 1) }

    before { login_as(member) }

    it "changes only the item in its own household" do
      patch household_inventory_item_path(household, item), params: { inventory_item: { name: "Bowls", quantity: 5 } }
      patch adjust_household_inventory_item_path(household, item), params: { delta: 1 }
      delete household_inventory_item_path(household, item)

      expect(InventoryItem.exists?(item.id)).to be false
      expect(other_item.reload.slice(:name, :quantity)).to eq("name" => "Plates", "quantity" => 1)
    end

    it "returns not found for another household's item, even for a member of both" do
      patch household_inventory_item_path(household, other_item), params: { inventory_item: { name: "Bowls" } }
      expect(response).to have_http_status(:not_found)

      patch adjust_household_inventory_item_path(household, other_item), params: { delta: 1 }
      expect(response).to have_http_status(:not_found)

      delete household_inventory_item_path(household, other_item)
      expect(response).to have_http_status(:not_found)

      expect(other_item.reload.slice(:name, :quantity)).to eq("name" => "Plates", "quantity" => 1)
    end
  end

  describe "dashboard card" do
    before { login_as(member) }

    def inventory_card
      get household_dashboard_path(household)
      Nokogiri::HTML(response.body).at_css(".dashboard-inventory-card")
    end

    it "links to the inventory and lists items at or below their threshold" do
      household.ensure_default_inventory!
      household.inventory_items.find_by!(name: "Dish soap").update!(quantity: 0)
      household.inventory_items.find_by!(name: "Toilet paper").update!(quantity: 2, low_stock_threshold: 2)
      household.inventory_items.find_by!(name: "Towels").update!(quantity: 4, low_stock_threshold: 2)

      card = inventory_card

      expect(card["href"]).to eq(household_inventory_items_path(household))
      expect(card.at_css(".dashboard-status").text.squish).to eq("2 low on stock")
      expect(card.text).to include("Kitchen · Out of stock (0 left)", "Bathroom · Low stock (2 left)")
      expect(card.text).not_to include("Towels")
    end

    it "shows all stocked when nothing is at or below its threshold" do
      household.ensure_default_inventory!
      expect(inventory_card.at_css(".dashboard-status").text.squish).to eq("All stocked")
    end
  end
end
