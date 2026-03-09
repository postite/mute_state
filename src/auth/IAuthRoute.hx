package auth;

using tink.CoreApi;

using tink.pure.List;
//import app.Session;

import tink.http.Response;
import auth.User;
import cross.SqlTools;

import cross.Tools;


typedef AuthContext=#if server
 tink.web.routing.Context.AuthedContext<auth.User,app.UserSession>
 #else
 tink.web.routing.Context
 #end

interface IAuthRoute {


        @:get('/setup/')
        public function setup():Promise<MSG>;
        @:get("/allUsers")
        public function allUsers():Promise<List<User>> ;
        @:get('/loginpage')
        public function loginPage():tink.template.Html;

        @:post('/recUser/')
        public function recUser(body:OTTOMail):Promise<Noise> ;
        
        @:get("/allUsersProfile")
        public function allUsersProfile():Promise<List<UserProfile>> ;
        @:get("/allProfile")
        public function allProfile():Promise<List<Profile>> ;
        @:get('/profile/$id')
        public function profile(id:Int):Promise<UserProfile> ;
       
        @:consumes('application/json')
        @:post('/recProfile/')
        public function recProfile(body:Profile):Promise<Noise> ;
        
	@:get('/addNoLogUser/$name')
        public function addNoLogUser(name:String):Promise<Noise> ;
	
        @:get('/deleteUser/$id')
        public function deleteUser(id:Int):Promise<Noise> ;

        @:patch('update')
        public function upatche(body:PatchString):Promise<Noise>;

      // @:produces('application/json')
        @:post('/otto/')
        #if server
        public function otto(body:OTTO,context:AuthContext):Promise<OutgoingResponse>;
        #else
        public function otto(body:OTTO,context:AuthContext):Promise<Noise>;
        #end

        @:post('/signup')
        public function signup(body:OTTOMail):Promise<Noise>;

        @:get('/logout') 
	public function logout(context:AuthContext):OutgoingResponse;

        @:get('/connectedUser') 
        public function connectedUser(context:AuthContext):Promise<Option<User>>;
        
        @:get('/recup/$mail')
        public function recup(mail:String):Promise<MSG>;

        @:post('/restore/')
        public function restore(body:{id:Int,pass:String}):Promise<Noise>;

        

                

}