#Exercise 1: Define an Empty Vehicle Class

class Vehicle:
    pass

print(Vehicle)



#Exercise 2: Vehicle Class with Instance Attributes

class Vehicle:

    def __init__(self, name, max_speed, mileage):
        self.name = name
        self.max_speed = max_speed
        self.mileage = mileage


vehicle1 = Vehicle("Tesla Model S", 250, 18)

print(
    f"Vehicle Name: {vehicle1.name}, "
    f"Speed: {vehicle1.max_speed}, "
    f"Mileage: {vehicle1.mileage}"
)


#Exercise 3: Rectangle Class with Area & Perimeter

class Rectangle:

    def __init__(self, length, width):
        self.length = length
        self.width = width

    def area(self):
        return self.length * self.width

    def perimeter(self):
        return 2 * (self.length + self.width)
 
a = float(input("Enter length: "))
b = float(input("Enter width: "))

rect = Rectangle(a, b)

print("Area =", rect.area())
print("Perimeter =", rect.perimeter())




#Exercise 4: Student Class with Average Grade

class Student:

    def __init__(self, name, marks):
        self.name = name
        self.marks = marks

    def average(self):
        return sum(self.marks) / len(self.marks)

a = input("Enter student's name: ")
score = input("Enter marks separated by commas: ").split(',')
score = [float(x) for x in score]  # convert strings to numbers

s1 = Student(a, score)  # no extra brackets — score is already a list

print(f"{s1.name}'s Average Grade: {s1.average()}")


#Exercise 5: Product Class with Stock Value Calculator

class Product:

    def __init__(self, name, price, quantity):
        self.name = name
        self.price = price
        self.quantity = quantity

    def total_value(self):
        return self.price * self.quantity


p1 = Product("Laptop", 899.99, 5)

print(f"Total stock value of {p1.name}: ${p1.total_value():.2f}")



#Exercise 6: Bank Account with Deposit & Overdraw Protection

class BankAccount:

    def __init__(self, balance):
        self.balance = balance

    def deposit(self, amount):
        self.balance += amount
        print("Balance after deposit:", self.balance)

    def withdraw(self, amount):
        if amount <= self.balance:
            self.balance -= amount
            print("Balance after withdrawal:", self.balance)
        else:
            print("Insufficient funds. Current balance:", self.balance)


account = BankAccount(1000)

account.deposit(500)

account.withdraw(200)

account.withdraw(2000)



#Exercise 7: Light Class with On/Off State Toggle

class Light:

    def __init__(self):
        self.is_on = False

    def turn_on(self):
        self.is_on = True
        print("Light is ON")

    def turn_off(self):
        self.is_on = False
        print("Light is OFF")

    def status(self):
        if self.is_on:
            print("Current status: ON")
        else:
            print("Current status: OFF")


light = Light()

light.turn_on()
light.status()

light.turn_off()
light.status()




#Exercise 9: Temperature Class with Unit Converters

class Temperature:

    def __init__(self, celsius):
        self.celsius = celsius

    def to_fahrenheit(self):
        return (self.celsius * 9 / 5) + 32

    def to_kelvin(self):
        return self.celsius + 273.15


t = Temperature(100)

print("Celsius:", t.celsius)
print("Fahrenheit:", t.to_fahrenheit())
print("Kelvin:", t.to_kelvin())


#Exercise 10: Notebook Class with Add & Display Notes

class Notebook:

    def __init__(self):
        self.notes = []

    def add_note(self, note):
        self.notes.append(note)

    def show_notes(self):
        for index, note in enumerate(self.notes, start=1):
            print(f"{index}. {note}")


book = Notebook()

book.add_note("Buy groceries")
book.add_note("Read a book")
book.add_note("Call the doctor")

book.show_notes()