package cross;


import tink.template.Html;
import auth.User;
import cross.Tools.MSG;
import app.UserSession;
import routes.ScenarioRoute;
import tink.Url;
import tink.http.Response.OutgoingResponse;

typedef AuthContext=#if server

 tink.web.routing.Context.AuthedContext<auth.User,UserSession>
 #else
 tink.web.routing.Context
  
 #end
interface ICrossRoot{

   
    @:sub
    public var autho:auth.IAuthRoute;
    @:sub
    public var story:ScenarioRoute;
  


    @:post('/otto')
    #if server
    public function otto(body:OTTO,context:AuthContext):Promise<OutgoingResponse>;
    #else
    public function otto(body:OTTO,context:AuthContext):Promise<Noise>;
    #end

    
    @:get('/logout') 
    #if server
	public function logout(context:AuthContext):OutgoingResponse;
    #else
	public function logout(context:AuthContext):Promise<Noise>;
    #end
    

}