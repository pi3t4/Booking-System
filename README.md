# CLI Lab Booking System

## 📌 Overview

This project is a simple Command Line Interface (CLI) Lab Booking System built using Ruby. It allows users to book lab resources, prevents double booking, and supports cancellation of bookings.

---

## ⚙️ Features

* Create users and resources
* Book available resources
* Prevent double booking
* Cancel bookings
* Automatically update resource availability
* Basic test coverage using Minitest

---

## 🧠 Reflection

### 1. What part was easiest?

The easiest part was creating the `User` and `Resource` classes. These were straightforward because they mainly involved defining attributes and simple methods like checking availability. There was no complex logic involved, so it was easy to implement and understand.

---

### 2. What part was hardest?

The hardest part was implementing the booking logic, especially ensuring that a resource could not be double-booked. It required careful thinking about how the `Resource` and `Booking` classes interact and when to enforce validation rules. Managing the state of a resource across booking and cancellation was also challenging.

---

### 3. What bug did you face, and how did you fix it?

One bug I encountered was that after cancelling a booking, the resource was still marked as unavailable. This happened because I forgot to clear the current booking from the resource.

To fix this, I added a method in the `Resource` class to clear the booking:

```ruby
def clear_booking
  @current_booking = nil
end
```

Then I made sure to call this method inside the `cancel` method of the `Booking` class. This ensured that once a booking is cancelled, the resource becomes available again.

---

## 🚀 How to Run

### Run the application:

```bash
ruby app.rb
```

### Run tests:

```bash
ruby test/test_booking.rb
```

---

## 📁 Project Structure

```
lab_booking/
  app.rb
  user.rb
  resource.rb
  booking.rb
  errors.rb
  test/
    test_booking.rb
```

