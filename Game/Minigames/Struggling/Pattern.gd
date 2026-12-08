extends Node2D

@export var supportsVerticalFlip: bool = true
@export var supportsHorizontalFlip: bool = true

func canFlipV():
	return supportsVerticalFlip

func canFlipH():
	return supportsHorizontalFlip

