package auth.client;

import cross.ICrossRoot;
using tink.CoreApi;

class LogMarkModel implements coconut.data.Model{


    @:constant
    var remote:tink.web.proxy.Remote<ICrossRoot>;

    @:editable
    var rev:Int=0;

    @:loaded
    var user:Option<User>={
        rev;
        remote.autho().connectedUser(); 
    }
    
    @:transition
    function logout(){
        return remote.logout().next(
            n->{rev:rev+1}
            );
    }

    @:transition
    function login(){
            return {rev:rev+1};
            
    }




}