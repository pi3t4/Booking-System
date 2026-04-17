require_relative "errors"
require_relative "booking"

# booking_manager.rb — Manages the collection of all bookings (Extension)

class BookingManager
  def initialize
    @bookings = []
  end

  # Creates and stores a new booking. Enforces role-based authorisation.
  def create_booking(user:, resource:)
    unless user.can_book?
      raise AuthorizationError,
            "User '#{user.name}' has role '#{user.role}' and is not allowed to create bookings. " \
            "Only students and assistants may book resources."
    end

    booking = Booking.new(user: user, resource: resource)
    @bookings << booking
    booking
  end

  # Returns all bookings that are currently active.
  def active_bookings
    @bookings.select(&:active?)
  end

  # Returns all cancelled bookings.
  def cancelled_bookings
    @bookings.select(&:cancelled?)
  end

  # Returns resources from the given list that are currently available.
  def available_resources(resources)
    resources.select(&:available?)
  end

  # Stretch: returns resources from the given list that match a category (case-insensitive).
  def search_by_category(resources, category)
    resources.select { |r| r.category.downcase == category.downcase }
  end

  # Cancels a booking by its index (1-based) in @bookings. Used by the CLI menu.
  def cancel_by_index(index)
    booking = @bookings[index - 1]
    raise BookingError, "No booking found at position #{index}." if booking.nil?

    booking.cancel!
    booking
  end

  def all_bookings
    @bookings
  end
end
