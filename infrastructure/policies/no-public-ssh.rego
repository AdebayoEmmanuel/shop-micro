package main

deny contains {"msg": msg} if {
    input.method == "POST"
    input.path == ["ssh", "public"]
    msg := "Public SSH access is not allowed."
}