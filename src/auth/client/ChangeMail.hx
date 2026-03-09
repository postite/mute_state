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


class ChangePass extends View{

    @:attr
    @:skipCheck
    var user:{identity:String};
    @:attr
    var act:String->Void;
  
    var pass:String=null;
    
    function render()
      <div>
      <h3>Hello {user.identity} vous pouvez changer votre mot de passe ici</h3>
      <Input name="pass" img={IconName.lock} onBlur={s->pass=s.Log("pass")} placeholder="pass" type={InputType.password} />        
      <Button text="ok" type={secondary} onClick={e->act.bind(pass)() }  />
      </div>;
  }