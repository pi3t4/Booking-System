require_relative "user"
require_relative "resource"
require_relative "booking"
require_relative "booking_manager"
require_relative "errors"
require_relative "constants"

# ─────────────────────────────────────────────────────────────────────────────
# app.rb — Lab Booking System Demo + Interactive CLI Menu (Stretch)
# ─────────────────────────────────────────────────────────────────────────────

# ── Helpers ──────────────────────────────────────────────────────────────────

SEPARATOR = ("─" * 60).freeze

def banner(title)
  puts "\n#{SEPARATOR}"
  puts "  #{title}"
  puts SEPARATOR
end

def print_ok(msg)  = puts "  ✅  #{msg}"
def print_err(msg) = puts "  ❌  #{msg}"
def print_info(msg)= puts "  ℹ️   #{msg}"

# ── Seed Data ─────────────────────────────────────────────────────────────────

USERS = [
  User.new(id: 1, name: "Mahi",   role: Roles::STUDENT),
  User.new(id: 2, name: "Jordan", role: Roles::ASSISTANT),
  User.new(id: 3, name: "Dean",   role: Roles::ADMIN),
].freeze

RESOURCES = [
  Resource.new(id: 1, name: "Microscope", category: "lab"),
  Resource.new(id: 2, name: "Projector",  category: "lecture"),
  Resource.new(id: 3, name: "Laptop",     category: "computing"),
  Resource.new(id: 4, name: "Router Kit", category: "networking"),
].freeze

MANAGER = BookingManager.new

# ── Core Demo Sequence ────────────────────────────────────────────────────────

banner("STEP 1 — Users & Resources Created")
USERS.each     { |u| print_info u }
RESOURCES.each { |r| print_info r }

banner("STEP 2 — Create a Valid Booking")
begin
  booking1 = MANAGER.create_booking(user: USERS[0], resource: RESOURCES[0])
  print_ok "#{booking1}"
rescue => e
  print_err e.message
end

banner("STEP 3 — Attempt a Conflicting Booking (same resource)")
begin
  MANAGER.create_booking(user: USERS[1], resource: RESOURCES[0])
  print_ok "Booking created (unexpected!)"
rescue BookingError => e
  print_err "Conflict blocked: #{e.message}"
end

banner("STEP 4 — Cancel the First Booking")
booking1.cancel!
print_ok "booking1 cancelled → status: #{booking1.status}"
print_ok "Microscope now available? #{RESOURCES[0].available?}"

banner("STEP 5 — Re-Book the Now-Available Resource")
begin
  booking2 = MANAGER.create_booking(user: USERS[1], resource: RESOURCES[0])
  print_ok "Re-booked successfully: #{booking2}"
rescue => e
  print_err e.message
end

banner("STEP 6 — Admin Cannot Create a Booking (Extension)")
begin
  MANAGER.create_booking(user: USERS[2], resource: RESOURCES[1])
rescue AuthorizationError => e
  print_err "Auth blocked: #{e.message}"
end

banner("STEP 7 — Active Bookings & Available Resources (Extension)")
puts "\n  Active bookings:"
MANAGER.active_bookings.each { |b| print_info b }
puts "\n  Available resources:"
MANAGER.available_resources(RESOURCES).each { |r| print_info r }

# ── CLI Text Menu (Stretch) ───────────────────────────────────────────────────

def cli_menu
  banner("INTERACTIVE CLI MENU")

  loop do
    puts "\n  1. List all resources"
    puts "  2. List available resources"
    puts "  3. Search resources by category"
    puts "  4. List active bookings"
    puts "  5. Create a booking"
    puts "  6. Cancel a booking"
    puts "  7. Quit"
    print "\n  Choose an option: "

    choice = $stdin.gets&.chomp

    case choice
    when "1"
      banner("All Resources")
      RESOURCES.each_with_index { |r, i| puts "  #{i + 1}. #{r}" }

    when "2"
      banner("Available Resources")
      avail = MANAGER.available_resources(RESOURCES)
      avail.empty? ? print_info("None available.") : avail.each { |r| print_info r }

    when "3"
      print "  Enter category (lab/lecture/computing/networking): "
      cat = $stdin.gets&.chomp.to_s
      results = MANAGER.search_by_category(RESOURCES, cat)
      banner("Resources in '#{cat}'")
      results.empty? ? print_info("No resources found.") : results.each { |r| print_info r }

    when "4"
      banner("Active Bookings")
      active = MANAGER.active_bookings
      active.empty? ? print_info("No active bookings.") : active.each_with_index { |b, i| puts "  #{i + 1}. #{b}" }

    when "5"
      banner("Create Booking")
      USERS.each_with_index  { |u, i| puts "  #{i + 1}. #{u}" }
      print "  Select user #: "
      u_idx = $stdin.gets&.chomp.to_i
      user = USERS[u_idx - 1]
      unless user
        print_err "Invalid user selection."
        next
      end

      RESOURCES.each_with_index { |r, i| puts "  #{i + 1}. #{r}" }
      print "  Select resource #: "
      r_idx = $stdin.gets&.chomp.to_i
      resource = RESOURCES[r_idx - 1]
      unless resource
        print_err "Invalid resource selection."
        next
      end

      begin
        b = MANAGER.create_booking(user: user, resource: resource)
        print_ok "Booking created: #{b}"
      rescue BookingError, AuthorizationError => e
        print_err e.message
      end

    when "6"
      banner("Cancel a Booking")
      active = MANAGER.active_bookings
      if active.empty?
        print_info "No active bookings to cancel."
        next
      end
      active.each_with_index { |b, i| puts "  #{i + 1}. #{b}" }
      print "  Select booking # to cancel: "
      b_idx = $stdin.gets&.chomp.to_i
      booking = active[b_idx - 1]
      unless booking
        print_err "Invalid selection."
        next
      end
      begin
        booking.cancel!
        print_ok "Booking cancelled."
      rescue BookingError => e
        print_err e.message
      end

    when "7"
      puts "\n  Goodbye! 👋"
      break

    else
      print_err "Unknown option. Please enter 1–7."
    end
  end
end

# Start the interactive menu
cli_menu
