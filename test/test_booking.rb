require "minitest/autorun"
require_relative "../user"
require_relative "../resource"
require_relative "../booking"
require_relative "../booking_manager"
require_relative "../errors"
require_relative "../constants"

class BookingTest < Minitest::Test
  def setup
    @user      = User.new(id: 1, name: "Mahi",  role: Roles::STUDENT)
    @user2     = User.new(id: 2, name: "Jordan", role: Roles::ASSISTANT)
    @admin     = User.new(id: 3, name: "Dean",   role: Roles::ADMIN)
    @resource  = Resource.new(id: 1, name: "Microscope", category: "lab")
    @resource2 = Resource.new(id: 2, name: "Projector",  category: "lecture")
    @manager   = BookingManager.new
  end

  # ── Core Tests ─────────────────────────────────────────────────────────────

  def test_booking_an_available_resource_creates_active_booking
    booking = Booking.new(user: @user, resource: @resource)

    assert_equal Statuses::ACTIVE, booking.status
    assert booking.active?, "Booking should be active"
    refute @resource.available?, "Resource should be marked as booked"
  end

  def test_booking_an_unavailable_resource_raises_booking_error
    Booking.new(user: @user, resource: @resource)

    error = assert_raises(BookingError) do
      Booking.new(user: @user2, resource: @resource)
    end

    assert_match "already booked", error.message
  end

  def test_cancelling_a_booking_changes_status_to_cancelled
    booking = Booking.new(user: @user, resource: @resource)
    booking.cancel!

    assert_equal Statuses::CANCELLED, booking.status
    assert booking.cancelled?, "Booking should be cancelled"
  end

  def test_cancelling_a_booking_makes_resource_available_again
    booking = Booking.new(user: @user, resource: @resource)
    refute @resource.available?, "Resource should be unavailable after booking"

    booking.cancel!

    assert @resource.available?, "Resource should be available again after cancellation"
  end

  # ── Edge Cases ──────────────────────────────────────────────────────────────

  def test_rebooking_after_cancellation_succeeds
    booking = Booking.new(user: @user, resource: @resource)
    booking.cancel!

    new_booking = Booking.new(user: @user2, resource: @resource)
    assert_equal Statuses::ACTIVE, new_booking.status
    refute @resource.available?
  end

  def test_cancelling_already_cancelled_booking_raises_error
    booking = Booking.new(user: @user, resource: @resource)
    booking.cancel!

    assert_raises(BookingError) { booking.cancel! }
  end

  # ── Extension: Role Validation ──────────────────────────────────────────────

  def test_invalid_role_raises_argument_error
    assert_raises(ArgumentError) do
      User.new(id: 99, name: "Ghost", role: "hacker")
    end
  end

  def test_admin_cannot_create_booking_via_manager
    error = assert_raises(AuthorizationError) do
      @manager.create_booking(user: @admin, resource: @resource)
    end

    assert_match "not allowed to create bookings", error.message
  end

  # ── Extension: BookingManager Queries ──────────────────────────────────────

  def test_active_bookings_returns_only_active
    b1 = @manager.create_booking(user: @user,  resource: @resource)
    b2 = @manager.create_booking(user: @user2, resource: @resource2)
    b1.cancel!

    active = @manager.active_bookings
    assert_equal 1, active.length
    assert_includes active, b2
    refute_includes active, b1
  end

  def test_available_resources_returns_only_free_resources
    @manager.create_booking(user: @user, resource: @resource)

    available = @manager.available_resources([@resource, @resource2])
    assert_equal 1, available.length
    assert_includes available, @resource2
    refute_includes available, @resource
  end

  # ── Stretch: Category Search ────────────────────────────────────────────────

  def test_search_by_category_returns_matching_resources
    results = @manager.search_by_category([@resource, @resource2], "lab")
    assert_equal 1, results.length
    assert_includes results, @resource
  end

  def test_search_by_category_is_case_insensitive
    results = @manager.search_by_category([@resource, @resource2], "LAB")
    assert_equal 1, results.length
    assert_includes results, @resource
  end
end
