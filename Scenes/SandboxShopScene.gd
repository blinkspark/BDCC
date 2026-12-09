extends "res://Scenes/SceneBase.gd"

func _init():
	sceneID = "SandboxShopScene"

func _addPurchaseButton(itemName: String, price: int, action: String, description: String):
	var buttonText := itemName + " - " + str(price) + " credits"
	if(GM.pc.getCredits() >= price):
		addButton(buttonText, description, action)
	else:
		addDisabledButton(buttonText, description + "\nYou do not have enough credits.")

func _run():
	saynn("You browse the shop's small selection of goods.")
	say("Credits: " + str(GM.pc.getCredits()))
	_addPurchaseButton("Meal", 15, "buy_meal", "Eat a meal and satisfy your hunger.")
	_addPurchaseButton("Apple", 10, "buy_apple", "Buy an apple.")
	addButton("Return", "Leave the shop", "endthescene")

func _buyItem(itemID: String, itemName: String, price: int) -> bool:
	if(GM.pc.getCredits() < price):
		return false
	var item = GlobalRegistry.createItem(itemID)
	if(item == null):
		return false
	GM.pc.getInventory().addItem(item)
	GM.pc.addCredits(-price)
	addMessage("You bought " + itemName + " for " + str(price) + " credits.")
	return true

func _react(_action: String, _args):
	if(_action == "endthescene"):
		endScene()
		return
	if(_action == "buy_meal"):
		if(GM.pc.getCredits() < 15):
			return
		GM.main.sandbox.eat(1.0)
		GM.pc.addCredits(-15)
		addMessage("You bought a meal for 15 credits.")
		return
	if(_action == "buy_apple"):
		_buyItem("appleitem", "Apple", 10)
		return
