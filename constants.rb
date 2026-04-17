# constants.rb — Role and status constants for the Lab Booking System

module Roles
  STUDENT   = "student".freeze
  ASSISTANT = "assistant".freeze
  ADMIN     = "admin".freeze

  ALL = [STUDENT, ASSISTANT, ADMIN].freeze

  # Only these roles are allowed to create bookings
  ALLOWED_TO_BOOK = [STUDENT, ASSISTANT].freeze
end

module Statuses
  ACTIVE    = "active".freeze
  CANCELLED = "cancelled".freeze
end
