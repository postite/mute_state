package cross;




#if client
	typedef Id<T>=Int;
	typedef VarChar<T>=String;
	typedef DateTime=Date;
	typedef TinyInt=Int;
#end

//becaus' cannot update dynamic ! 
typedef PatchString={
	id:Int,
	field:String,
	value:String
}

