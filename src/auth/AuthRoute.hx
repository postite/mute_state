package auth;

import auth.IAuthRoute;
using tink.CoreApi;
using tink.pure.List;
//import app.Session;
using poscope.wire.Actor;
import auth.command.RecupCommand;
import poscope.wire.*;
import tink.template.Html;
import app.Lite;
import app.Lite.Db;
import auth.User;
import auth.User.OTTO;
import cross.SqlTools;
import cross.Tools;
import tink.http.Response.OutgoingResponse;
import app.UserSession;


class AuthRoute implements IAuthRoute {

	var db:Db;
	public function new(){
		this.db=Lite.connect();
	}

	//@:restrict(user.isAdmin)
	@:get
	public function setup():Promise<MSG>{
		return new auth.AuthApi(db).setup()
		.next(n->{msg:"OK"});
	}

	
	@:get('loginpage')
	public function loginPage():tink.template.Html{
	//	Layout.header = views.HeaderHome.render();
		//context.Log();
		return auth.views.Inscr.render()
		.withLayout()
        .addAction(auth.command.LoginCommand,{landing:".cocobox"}) ////todo change number here !!!
        .cleanAfter()
        .render();
	}

	@:post('/login')
	public function login(body:OTTOMail):Promise<Noise>{
		return new auth.AuthApi(db).login(body);
	}
	
	@:produces('application/json')
	@:get("allUsers")
	public function allUsers():Promise<List<User>> {
		return new auth.AuthApi(db).allUsers();
	}


	@:get("/allUsersProfile")
	public function allUsersProfile():Promise<List<UserProfile>>{
		return new auth.AuthApi(db).allUsersProfile();
	}

	@:get("/allProfile")
	public function allProfile():Promise<List<Profile>> {
		throw "not implmented";
	}

	@:get('/profile/$id')
	public function profile(id:Int):Promise<UserProfile> {
		throw "not implmented";
	}


	@:consumes('application/json')
	@:post('/recProfile/')
	public function recProfile(body:Profile):Promise<Noise> {
		trace( "recuser"+body);
		return new auth.AuthApi(db).recProfile(body);
	}

	@:post('/recUser')
	public function recUser(body:OTTOMail):Promise<Noise> {
		trace( "recuser"+body);
		return UserSession.signToken(body).next(
			tok->{
				var user:User = {identity: body.id, mail:body.mail ,token: tok};
				user;
			}
		).next(user->
			 new auth.AuthApi(db).recUser(user)
		).tryRecover(f->f.Log('error signup'));
	}

	@:produces('application/json')
	@:get('/addUser/$name/$mail')
	public function addUser(name:String,mail:String):Promise<Noise> {
		return new auth.AuthApi(db).addUser(name,mail);
	}

	@:get('/addNoLogUser/$name')
        public function addNoLogUser(name:String):Promise<Noise>{
			return addUser(name,"fake@fake.com");
	}

	@:get('/deleteUser/$id')
	public function deleteUser(id:Int):Promise<Noise> {
		return new auth.AuthApi(db).deleteUser(id);
	}

	@:accepts('application/json')
	@:patch('update')
	public function upatche(body:PatchString):Promise<Noise>{
		return new auth.AuthApi(db).update(body);
		
	}

	@:post('update')
	public function update(body:PatchString):Promise<Noise>
		return new auth.AuthApi(db).update(body);
	
	@:produces('application/json')
	@:get('/clean')
	public function clean()
		return new auth.AuthApi(db).clean()
		.next(
			p->haxe.Json.stringify(p)
		);

	@:produces('application/json')
	@:get('/prof')
	public function prof()
		return new auth.AuthApi(db).getUserProfile(1)
		.next(
			p->haxe.Json.stringify(p)
		);



	//@:produces('application/json')
	//@:header("authorization", "aladdin:$apr1$ZjTqBB3f$IF9gdYAGlMrs2fuINjHsz")
	//@:post('/otto')
	public function otto(body:OTTO,context:tink.web.routing.Context.AuthedContext<auth.User,app.UserSession>):Promise<OutgoingResponse>{
		body.Log("otto");
		//var cok=HeaderField.setCookie("token","",{expires: Date.fromTime((Date.now().getTime()+3600).Log("date"))});
		//var body= {id:"otto", pass:"toto"};
		// return  OutgoingResponse.blob(
		// 			OK,
		// 			'popop',
		// 			'application/json',
		// 			[cok]
		// 	);
		return UserSession.signToken(body)
		.next(tok->
			UserSession.verifyToken(tok).next(n->tok.Log('tok verified'))

		)
		//return context.session.get().CookieResponse(body);
		.next(tok->AuthApi.getInstance().logintok(cast body,tok)
		)
		.next(b->{
				if(b)		
			 	return context.session.get().tokCookieResponse(body);

				return  new tink.Error (403,'pad de token correspondant _erreur d\'authetification');
	})

	.tryRecover(f->return Failure(new tink.Error(403, "pas d'utilisateur.ice à ce nom là ! "))
	);
		
	// 	//	new OutgoingRequest(req.header.concat([new HeaderField(AUTHORIZATION, '$scheme $token')]), req.body));
	 }

	@:post('/signup')
	public function signup(body:OTTOMail){

		return UserSession.signToken({id:body.id,pass:body.pass}) //OTTO not OTTOMail
		.next(tok->
			{
				identity:body.id,
				mail:body.mail,
				token:tok
			}
			)
		.next( u->{
			 AuthApi.getInstance().recUser(cast u);
			 
		})
		.next(i->Noise)
		.tryRecover(f->f.Log('error signup'));
		
	}

	@:get('/logout') 
	public function logout(context:tink.web.routing.Context.AuthedContext<User,UserSession>){
			
			return 
			
			context.session.get().clearCookieResponse();
			
	}
	
	@:get('/connectedUser') 
	public function connectedUser(context:tink.web.routing.Context.AuthedContext<User,UserSession>):Promise<Option<User>>{
			return context.user;
			//return AuthApi.getInstance().;
	}


	@:get('/profile/$id')
	public function getProfile(id:Int):Promise<UserProfile>{
		return AuthApi.getInstance().getUserProfile(id)
		.tryRecover(f->f.Log());
	}

	@:produces('application/json')
	@:get('/recup/$mail')
     public function recup(mail:String):Promise<MSG>{
		 return AuthApi.getInstance().recup(mail)
		 .next(str->{msg:str})
		 .tryRecover(f->new tink.Error(404, "nous ne connaissons pas cet email :/"));
	 }

	 
		 //crypte moi ça 
	@:produces('text/html')
	@:get('/recupPage/$xid')
	public function recupPage(xid:String):Html{
		var id:Int=Std.parseInt(haxe.crypto.BaseCode.decode(xid,"32"));
		return AuthApi.getInstance().getById(id.Log()).Log("byid")
		.next(u-> auth.views.Inscr.render()
		.withLayout()
		.addScript("/nude.js")
	    .addAction(auth.command.RecupCommand,{ id:id,user:u,landing:".cocobox"})
		.render()
		);
	}

	@:produces('application/json')
	@:get('/testById/$id')
	public function testById(id:Int):tink.template.Html{
		 return AuthApi.getInstance().getById(id.Log()).Log("byid")
		 .next(u-> auth.views.Inscr.render()
		.withLayout()
		.render()
		);
	}
	

	@:post('/restore/')
    public function restore(body:{id:Int,pass:String}):Promise<Noise>{
			//return Promise.NOISE;
			return AuthApi.getInstance().restore(body);
		
		}



}