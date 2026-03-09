package auth;
import cross.SqlTools;
#if server
import tink.sql.Types;
#end

typedef OTTO={
    id:String,
    pass:String
}
typedef OTTOMail= OTTO &{
	mail:String
}


enum abstract Access(Int) from Int to Int{
	var BASIC=0;
	var ADMIN=1;
	var SUPERADMIN=2;
}



@:pure
typedef User = {
	@:autoIncrement @:primary @:optional public final id:Id<User>;
	public final identity:#if server VarChar<255>#else String #end;
	 public final mail:#if server VarChar<255>#else String #end;
	@:optional public final token:#if server VarChar<255>#else String #end;
	@:optional public final access:#if server tink.sql.Types.TinyInt#else Access #end;
}

@:pure
typedef Profile={
	@:autoIncrement @:primary @:optional final id:Id<Profile>;
	public final user_id :Id<User>;
	public final name:#if server VarChar<255>#else String #end;
	@:optional public final tel:#if server VarChar<255>#else String #end;

}

@:pure
typedef UserProfile = Profile & {
	final mail:#if server VarChar<255>#else String #end;
	final profile_id:#if server Int#else Int #end;
	final access:#if server TinyInt#else Access #end;

}


class UserTools{
	

public static function isAdmin(user:User):Bool{
	//return (user.access:Int)==Access.ADMIN;
	return (user.access:Int)!=null;
	//return true;
}
}