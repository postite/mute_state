package auth;
#if server
import tink.sql.OrderBy;
//import app.Interfaces;

using tink.CoreApi;

import tink.pure.List;
import tink.Anon;
import tink.Anon.*;

import cross.Config;
import mailing.MailApi;

import auth.User;
import app.Lite.Db;

import cross.SqlTools;

import app.UserSession;

class AuthApi {

	public static var db:Db;

	private static var _instance:AuthApi=null;

	static public function getInstance():AuthApi{
			if( _instance ==null)
				_instance = new AuthApi(db);
			return _instance;
	}

	public function new(_db:Db) {
		db =if (_db==null)
			 db=app.Lite.connect();
			 else
		_db;
		
	}

	public function login(otto:OTTO):Promise<Bool>{
		
		return db.User.where(User.identity==otto.id).first()
		.next(me->true);
		
	}
	public function logintok(otto:OTTO,token:String):Promise<Bool>{
		
		return db.User.where(User.identity==otto.id).where(User.token==token.Log()).first()
		.next(me->true)
		.tryRecover(f-> new Error(403,"vos identifiants ne sont ps reconnus ") );
		
	}

	public function setup():Promise<Noise>{
		return 
			
			// db.User.drop()
			// .next(u->db.Profile.drop())
			Promise.NOISE
			.next(n-> db.User.create())
			.next(n->db.Profile.create())
			.next(n->{msg:"setup done!"});
		
	}


	public function reset():Promise<Noise>{
		return 
			
			db.User.drop()
			.next(u->db.Profile.drop())
			//Promise.NOISE
			.next(n-> db.User.create())
			.next(n->db.Profile.create())
			.next(n->{msg:"setup done!"});
		
	}


	public function allUsers():Promise<List<User>> {
		// return db.User.create();
		return db.User.all().next(u -> List.fromArray(u));
	}
	public function allProfile():Promise<List<Profile>> {
		// return db.User.create();
		return db.Profile.all().next(u -> List.fromArray(u));
	}

	public function allUsersProfile():Promise<List<UserProfile>>
	{
		// return db.User.create();
		return db.Profile.join(db.User).on(Profile.user_id== User.id)
		.select(
			{
				//id:Profile.id,
				profile_id:Profile.id,
				name:Profile.name,
				id:User.id,
				mail:User.mail,
				tel:Profile.tel,
				user_id:User.id,
				access:User.access
		})
		.all().next(u -> List.fromArray(cast u));
	}

	public function getById(id:Int):Promise<User>{
		return cast db.User.where(User.id == id).first();
  }

	public function getByName(name:String):Promise<User>{
	      return cast db.User.where(User.identity == name).first();
	}

	public function getByToken(tok:String):Promise<User>{
		return cast db.User.where(User.token == tok).first();
  	}

	// public function getById(id:Int):Promise<User>{
	//       return cast db.User.select({name: User.name}).where(db.User.id == 1).first();
	// }
	

	// lowercase ?
	public function recUser(u:User):Promise<Noise> {
		if( u.access==null)
		u=Anon.merge(u,{access:0});
		
		return Promise.inSequence([exists(u.identity),existsMail(u.mail)])
		.next(tab->{
			if( tab[0].satisfies(f->true) ) return new Error("name exists");
			if ( tab[1].satisfies(f->true) ) return new Error("mail exists");

			 db.User.insertOne(u.Log("recUser"))
			 	.next(
					id->recProfile({user_id:id,name:u.identity})
					.next(noise->id)//return user id;
				);

		 }
		).next(id->{
			return new MailApi().send(
			[u.mail],
			"bienvenue a nuenSlip",
			'hello ${u.identity},\n bienvenu.e à nuEnslip' 
			);
			
			}
		);
		
	}

	

	public function recUserProfile(u:UserProfile):Promise<Noise> {
		return db.User.insertOne({identity:u.name, mail:u.mail});
	}

	public function recProfile(u:Profile):Promise<Noise> {
		return db.Profile.insertOne(u);
	}

	public function exists(name:String):Promise<Option<User>>{
		return db.User.where(u->u.identity==name)
		.first()
		.next(u->Some(u))
		.tryRecover(er->None);
	}
	public function existsMail(mail:String):Promise<Option<User>>{
		return 		
		db.User.where(u->u.mail==mail)
		.first()
		.next(u->Some(u))
		.tryRecover(er->None);
		
	}

	public function addNoLogUser(name:String):Promise<Noise>{
		return addUser(name,"fakeMail@postite.com");
	}

	public function addUser(name:String, mail:String):Promise<Noise> {
		if (name == "" || name == null )
			return Failure(new Error("no Name ").Log()); // better throw https err.
		if( mail==null || mail=="")
			return Failure(new Error("no Mail ").Log()); // better throw https err.
		return exists(name).next(
			opt->return switch (opt){
			case Some(u): Failure(new Error("name exists").Log()); // better throw https err.
			case None: recUser({identity:name,mail:mail});
			}
		);
	}
// remove user with no 
	public function clean(){
		return db.User.join(db.Profile).on(User.id != Profile.user_id)
		.select({id:User.id}).all()
		.next(p-> p.Log())
		.next(tab->
			tab.map(uz->
				db.User.delete({where:u->u.id==uz.id})
				.next(i->
				db.Profile.delete({where:u->u.user_id==uz.id})
				)
			)
		);
		
	}

	// @:todo delete user_id in UserDate
	public function deleteUser(id:Int):Promise<Noise> {
		// if( name=="" || name==null)
		// return Failure(new Error("no Name")); //better throw https err.
		return db.User.delete({where:u->u.id==id})
		.next(i->
			db.Profile.delete({where:u->u.user_id==id})
			)
		.next(i->Noise);

	}


	public function updateUser(patch:PatchString):Promise<Noise> {
		// if( name=="" || name==null)
		// return Failure(new Error("no Name")); //better throw https err.
		// db.User.update(u->{var t:tink.sql.expr.Field<String,User>=Reflect.field(u,patch.field);trace(t);$type(t);$type(u.name);[t.set(val)];},{ where: u->u.id==id});
		patch.Log("patch");

		return  db.User.update(
			u->{
				//this casting is important !!!
				switch patch.field{
					case "identity": 
						return [u.identity.set(patch.value)];
					case _: throw new Error("nothing to update here !");
				}
			},
				
				{ where: u->u.id==patch.id}
			);

	}

	public function update(patch:PatchString):Promise<Noise> {
		// if( name=="" || name==null)
		// return Failure(new Error("no Name")); //better throw https err.
		// db.User.update(u->{var t:tink.sql.expr.Field<String,User>=Reflect.field(u,patch.field);trace(t);$type(t);$type(u.name);[t.set(val)];},{ where: u->u.id==id});
		patch.Log("patch");
		switch (patch.field){
			case  'mail':
				return   db.User.update(
					u->{
						var t:tink.sql.expr.Field<Dynamic,User>=Reflect.field(u,patch.field);
						var val=patch.value.Log("val");
						return [t.set(val)];
					}
					,
					{ where: u->u.id==patch.id}
					
				);
			case 'name':
				//todo resign token !!!! 
				return db.User.update(u->[u.identity.set(patch.value)],{where:u->u.id==patch.id})
				.next(n->
					db.Profile.update(p->[p.name.set(patch.value)],{where:p->p.user_id==patch.id})
				);
		}
		return  db.Profile.update(
			u->{
				//this casting is important !!!
				var t:tink.sql.expr.Field<Dynamic,Profile>=Reflect.field(u,patch.field);
				//$type(u);
				//$type(t);
				//t.Log("t");
				var val=patch.value.Log("val");
				return [t.set(val)];}
				,
				{ where: u->u.id==patch.id}
			);
		
		
	}
	function createUser(){
		return {id:33,name:"david"};
	}


	public function getUserProfile(user_id:Int):Promise<UserProfile>
	{
		return cast db.User.leftJoin(db.Profile)
		.on(User.id == Profile.user_id)
		.select({
				profile_id:Profile.id,
				name:Profile.name,
				id:User.id,
				mail:User.mail,
				tel:Profile.tel,
				user_id:User.id,
				access:User.access
			}
		)
		.where(User.id == user_id)
		.first();
		
	}


	static function generateRecupMail(user:User){
			//https?

		var ingredients= haxe.crypto.BaseCode.encode('${user.id}',"32");

		return 'http://${Config.IP}:${Config.PORT}/auth/recupPage/$ingredients';
	
	}

	


	public function recup(mail:String):Promise<String>{
		mail.Log("recup");
		return existsMail(mail).next(
			opt->{
				return switch(opt){
					case Some(user):
						new MailApi().send(
							[mail],
							'recuperation de mot de passe',
							' veuillez cliquer sur le lien suivant pour modifier votr mot de passe\n ${generateRecupMail(user)}'
							).next(
								n->"Vous avez du recevoir un Mail de notre part"
							);
					case None:
						new Error('nous ne connaissons pas ce mail');
				}
			}
		);
	}

	public function restore(obj:{pass:String,id:Int}):Promise<Noise>{

		//return Promise.NOISE;
		return db.User.where(u->u.id==obj.id)
		.first()
		.next(u->{
			var ot={id:u.identity,pass:obj.pass};
			return UserSession.signToken(ot);
		})
		.next(token->
			 db.User.update(u->[u.token.set(token)],{where:u->u.id==obj.id})
			);
	

	}
}
#end
