#2) You are given a string, remove all the duplicates and print the unique string.Use loop in the python

text = input("Enter a string: ")

result = ""

for ch in text:
    if ch not in result:
        result += ch

print("String without duplicates:", result)
