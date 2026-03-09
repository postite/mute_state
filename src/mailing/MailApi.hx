package mailing;
using tink.CoreApi;

import why.Email.EmailConfig;
import why.email.Nodemailer;

class MailApi{

    var mailer:Nodemailer;
    public static var config:TransporterConfig={
        host:"smtp-postite.alwaysdata.net",
	    port:587,
	    secure:false,
	    auth:{
		user:"atelier@postite.com",
		pass:"__pagl00p__",
	    }
    }

     static final mockemail:EmailConfig={
        from:"atelier@postite.com",
        to:["david@postite.com"],
        subject:"sujet de ouf",
        content:{text:"popop",html:"content déé  <a href='/'>popo</a> ouf "}
    };
    public function new(){
        mailer= new Nodemailer(config);
        
    }

    // public function send(?email:EmailConfig){
    //    return  mailer.send(email).next(n->{"oh yeah!".Log();n;});
    // }

    public function send(dest:Array<why.email.Address>,subject:String,htmlText:String, ?attachs:Array<String>):Promise<Noise> {
        var email:EmailConfig={
            from: mockemail.from,
            to:dest,
            subject:subject,
            content:{text:htmlText,html:htmlText}
        }
        return  mailer.send(email).next(n->{"oh yeah!".Log();n;});
    }


    


}