package model;

import org.apache.commons.codec.digest.DigestUtils;

public class User {
private String user_id;
private String password;
private String hash;
private int money;
public User(String id, String pass) {
this.user_id=id;
this.password=pass;
this.hash=DigestUtils.sha256Hex(pass);
this.money=1000;

}
public User() {
	
}
public String getUser_id() {
	return user_id;
}
public String getHash() {
	return hash;
}
public void setHash(String hash) {
	this.hash = hash;
}
public void setUser_id(String user_id) {
	this.user_id = user_id;
}
public String getPassword() {
	return password;
}
public void setPassword(String password) {
	this.password = password;
}
public int getMoney() {
	return money;
}
public void setMoney(int money) {
	this.money = money;
}
}
