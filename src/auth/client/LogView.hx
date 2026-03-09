package auth.client;
#if client
class LogView extends coconut.ui.View{

    @:attr
    public var model:LogModel;

    

    public function render()
        <div>
              <p>login</p>
              <if {model.connectedUser==None} >
              <Inscript act=${model.ottoed} withEmail={false}/>
              </if>
              <LogMark {...model.logmarkModel} />
              <if {model.connectedUser==None} >
              <RecupMail act=${model.recup} />
              <p>signup</p>
              <Inscript act=${model.remote.autho().signup}/>
              </if>
    </div>;

}
#end