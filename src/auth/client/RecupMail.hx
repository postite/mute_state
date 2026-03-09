package auth.client;

import fomantic.Types;
import fomantic.Icon;
import fomantic.Input;
import fomantic.Button;
import fomantic.Label;
import fomantic.Form;
using Debug;
import js.jquery.Helper.*;
using tink.CoreApi;
import coconut.ui.View;

class RecupMail extends View{

    var mail:String=null;
  
    @:attr
    var act:String->Promise<{msg:String}>;
  
    @:state
    var msg:String=null;
  
  
    function doIt(e){
      act(mail.Log("mailup"))
        .next(s->msg=s.msg.Log())
        .tryRecover((er:tink.Error)->{
          var t:{error:String}=haxe.Json.parse(er.data);
          //var t=haxe.Json.parse(er.Log().message);
          msg= t.error;
          //er;
        });
    }
    
    function render()
      <div>
      <h3>Vous avez oublié votre mot de pass? renseignez votre mail pour le regenerer</h3>
      <Input name="email" img={IconName.lock} onBlur={s->mail=s.Log("mail")} placeholder="mail" type={InputType.email}/>        
      <Button text="ok" type={secondary} onClick={doIt} />
      <if {msg!=null}>
        <Label>{msg}</Label>
      </if>
      </div>;
  }