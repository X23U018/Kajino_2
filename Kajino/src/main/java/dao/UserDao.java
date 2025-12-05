package dao;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.util.ArrayList;
import java.util.List;

import model.User;

public class UserDao extends BaseDao{

	public boolean findByIdAndPassword(User user) {
		boolean isLogin=false;
		try {
			this.connect();
			String sql = "SELECT user_id, hash FROM user WHERE user_id=? AND hash=?";
			PreparedStatement ps=con.prepareStatement(sql);
			ps.setString(1, user.getUser_id());
			ps.setString(2, user.getHash());
			ResultSet rs=ps.executeQuery();
			if(rs.next()) {
				isLogin=true;
			}else {
			}
		}catch(Exception e) {
			e.printStackTrace();
		}finally {
			try {
				this.disConnect();
			}catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return isLogin;
	}

	
	

public void CreateData(User user) throws SQLIntegrityConstraintViolationException {
	try {
		this.connect();
		String sql = "INSERT INTO user (user_id, hash,password, money) VALUES (?, ?, ?, ?);";
		PreparedStatement ps = con.prepareStatement(sql);
		// バインド変数に検索条件を設定する
		ps.setString(1, user.getUser_id());
		ps.setString(2, user.getHash());
		ps.setString(3, user.getPassword());
		ps.setInt(4, user.getMoney());

		// 登録処理を実行
		  ps.executeUpdate(); 
		 
	 } catch (SQLIntegrityConstraintViolationException e) {
	        // そのまま呼び出し元に投げる
	        throw e;
	    } catch (Exception e) {
	        e.printStackTrace();
	}finally {
		try {
			this.disConnect();
		}catch (SQLException e) {
			e.printStackTrace();
		}
	}
}

public boolean changeData(User user) {
    boolean isSuccess = false;
    try {
        this.connect();
        String sql = "UPDATE user SET money = ? WHERE user_id = ?";
        PreparedStatement ps = con.prepareStatement(sql);
        ps.setInt(1, user.getMoney());
        ps.setString(2, user.getUser_id());
        
        int rowsAffected = ps.executeUpdate();
        if (rowsAffected > 0) {
            isSuccess = true;
        }
    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        try {
            this.disConnect();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    return isSuccess;
}

public List<User> getTop10RankingByMoney() {
    List<User> rankingList = new ArrayList<>();
    try {
        this.connect();
        String sql = "SELECT user_id, password, hash, money FROM user ORDER BY money DESC LIMIT 10";
        PreparedStatement ps = con.prepareStatement(sql);
        ResultSet rs = ps.executeQuery();
        
        while (rs.next()) {
            User user = new User();
            user.setUser_id(rs.getString("user_id"));
            user.setPassword(rs.getString("password"));
            user.setHash(rs.getString("hash"));
            user.setMoney(rs.getInt("money"));
            rankingList.add(user);
        }	
    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        try {
            this.disConnect();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    return rankingList;
}

public User getUser(String user_id,String password) {
    try {
        this.connect();
        String sql = "SELECT * FROM user WHERE user_id = ? AND password = ?";
        PreparedStatement ps = con.prepareStatement(sql);
        
        ps.setString(1, user_id);
        ps.setString(2, password);
        
        ResultSet rs = ps.executeQuery();
        
        while (rs.next()) {
            User user = new User();
            user.setUser_id(rs.getString("user_id"));
            user.setPassword(rs.getString("password"));
            user.setHash(rs.getString("hash"));
            user.setMoney(rs.getInt("money"));
           return user; 
        }	
    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        try {
            this.disConnect();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    return null;
}
}


