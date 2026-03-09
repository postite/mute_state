package auth.client;
import cross.ICrossRoot;
using tink.CoreApi;
#if client
class LogModel implements coconut.data.Model {



    @:computed
    public var logmarkModel:LogMarkModel= new LogMarkModel({remote:remote});

    @:constant
    var remote:tink.web.proxy.Remote<ICrossRoot>;

    @:computed
    public var connectedUser:Option<User>={ switch (logmarkModel.user){
        case Done(s):s;
        case Loading:None;
        case Failed(f):None;
    } }

   
   
  public function recup(mail){
        "recup".Log();
        return cast remote.autho().recup(mail);
    }

  public function ottoed(e){

        return remote.otto({id:e.id,pass:e.pass}.Log("mdp")).next(
            n->{
                n.Log("req");
                logmarkModel.login();
                Noise;
            }
        )
       // .mapError(e->e.Log('ero'))
        .tryRecover((err:Error)->{
            err.Log('ioo');
           switch(err.code){
               case 403: trace("hop");
               case _:trace(" nj");
        }
            err;
        });
    }
   
    public function new(){}




}

#end