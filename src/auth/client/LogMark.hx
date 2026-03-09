package auth.client;

#if client

import fomantic.Icon.IconName;
import tink.state.Promised;
import fomantic.*;
import auth.User;
using tink.CoreApi;
class LogMark extends coconut.ui.View{
    
    @:attr
    var logout:Void->Void;
    @:attr
    var user:Promised<Option<User>>;

    function render()
        <div class="logmark">
            <switch {user}>
            <case {Done(optu)}>
                <switch {optu}>
                    <case {Some(u)}>
                    <Label>{u.identity}</Label>
                    <Button onClick={e->logout()} text="logout" img={IconName.minus}/>
                    <case {None}>
                </switch>
            <case {Loading}>
            <case {Failed(f)}>
            </switch>
        </div>;

}


#end