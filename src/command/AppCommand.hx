package command;

import coconut.Ui.hxx;
import js.Browser.document as doc;
import tink.web.proxy.Remote;
import comps.BookingApp;
import cross.ICrossRoot;
import coconut.UI.Renderer;

class AppCommand<T> implements poscope.wire.ICommand<Noise> {
    var r:Remote<ICrossRoot>;
    public function new(r:Remote<ICrossRoot>) {
            this.r=r;
    }
    public function execute<T>(?data:T):Promise<Noise> {
      
        doc.addEventListener("DOMContentLoaded", init.bind(
           cast  doc.querySelector(untyped (data.landing))));  
        return Promise.NOISE;
    }

    function init(element:js.html.DivElement) {

    var model= new comps.BookingState({remote:r});
    Renderer.mount(element,hxx('<BookingApp  state={model} />'));

    }
}

