require_relative "errors"
require_relative "constants"

# booking.rb — Represents a single resource booking

class Booking
  attr_reader :user, :resource, :status, :created_at

  def initialize(user:, resource:)
    unless resource.available?
      raise BookingError, "Resource '#{resource.name}' is already booked and cannot be reserved again."
    end

    @user       = user
    @resource   = resource
    @status     = Statuses::ACTIVE
    @created_at = Time.now

    resource.assign_booking(self)
  end

  def active?
    @status == Statuses::ACTIVE
  end

  def cancelled?
    @status == Statuses::CANCELLED
  end

  def cancel!
    raise BookingError, "Booking is already cancelled." if cancelled?

    @status = Statuses::CANCELLED
    @resource.clear_booking
  end

  def to_s
    "Booking(#{@user.name} → '#{@resource.name}' | #{@status} | #{@created_at.strftime('%Y-%m-%d %H:%M:%S')})"
  end
end
