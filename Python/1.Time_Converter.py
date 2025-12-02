# 1) Given number of minutes, convert it into human readable form. 

total_minutes = int(input("Enter total minutes: "))


hours = total_minutes // 60
minutes = total_minutes % 60


if hours > 0 and minutes > 0:
    print(f"{hours} hrs {minutes} minutes")
elif hours > 0:
    print(f"{hours} hrs")
else:
    print(f"{minutes} minutes")
