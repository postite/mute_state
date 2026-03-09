package auth.command;


import tink.web.proxy.Remote;
#if client
import js.Browser.document as doc;
import coconut.Ui.hxx;
import js.jquery.Helper.*;
import auth.client.Inscript;
import auth.client.LogMark;
using tink.io.Source;
#end
using tink.pure.List;
using tink.CoreApi;
import cross.ICrossRoot;
import auth.client.LogModel;
import auth.client.LogView;


@:keep
class LoginCommand implements poscope.wire.ICommand<Noise>{

    var acties:Array<Dynamic>;
    var remote:tink.web.proxy.Remote<ICrossRoot>;
    public function new(r) {
        this.remote =r;
	}

   #if client
    public function execute<T>(?data:T):Promise<Noise>{
        trace( "hello logincommand" + data);
        J().ready(e->{
        var landing=doc.querySelector(untyped (data.landing));
        trace( landing);
        //var logModel=new LogMarkModel({remote:remote});
        var logModel=new LogModel({remote:remote});

        // var ottoed=function(e){

        //     return remote.autho().otto({id:e.id,pass:e.pass}.Log("mdp")).next(
        //         n->{
        //             n.Log("req");
        //             logModel.login();
        //             Noise;
        //         }
        //     )
        //    // .mapError(e->e.Log('ero'))
        //     .tryRecover((err:Error)->{
        //         err.Log('ioo');
        //        switch(err.code){
        //            case 403: trace("hop");
        //            case _:trace(" nj");
        //     }
        //         err;
        //     });
        // }

        // return remote.testRoute().testOtto()
        // .next(s->{
        //     s.Log('cool');
        //     Noise;}
        //     )
        // .tryRecover(r->r.Log("rrr"));
        // }


        // return remote.testRoute().testpost()
        // .next(s->{
        //     s.Log('cool');
        //     Noise;}
        //     )
        // .tryRecover(r->r.Log("rrroooo"));
        // }


        // return remote.testRoute().otto({id:e.id,pass:e.pass}.Log("mdp")).next(
        //             n->{
        //                 n.Log("req");
        //                 Noise;
        //             }
        //         )
        //         .tryRecover(r->r.Log("nooo"));
        // }

           
          

        // var recup=function(mail){
        //     "recup".Log();
        //     return cast remote.autho().recup(mail);
            
        // }

        coconut.ui.Renderer.mount(landing,
            
              hxx('
              <LogView model={logModel}/>
              ')
           
        );
        });
        return Promise.lift(Noise);    
    }

    function init(){
        trace("init");        
    }

    #end

}