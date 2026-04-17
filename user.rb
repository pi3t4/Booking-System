require_relative "constants"

# user.rb — Represents a system user who can create bookings

class User
  attr_reader :id, :name, :role

  def initialize(id:, name:, role:)
    unless Roles::ALL.include?(role)
      raise ArgumentError, "Invalid role '#{role}'. Must be one of: #{Roles::ALL.join(', ')}"
    end

    @id   = id
    @name = name
    @role = role
  end

  def can_book?
    Roles::ALLOWED_TO_BOOK.include?(@role)
  end

  def to_s
    "User(##{@id} #{@name} [#{@role}])"
  end
end
