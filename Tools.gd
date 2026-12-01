extends Node

func round_to_dec(num, digit: int):
	return round(num * pow(10.0, digit)) / pow(10.0, digit)

func time_format(seconds: int) -> String:
	return "%02d:%02d" % [floor(seconds / 60), seconds % 60]
