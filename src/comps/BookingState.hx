package comps;


import model.Types;
import coconut.data.Model;
import tink.http.Client;
using tink.CoreApi;
import cross.ICrossRoot;
class BookingState implements Model {

  @:constant var remote:tink.web.proxy.Remote<ICrossRoot>;

  @:editable var selectedDate:Float = Date.now().getTime(); // Timestamp
  @:editable var artistId:Int = 1;
  @:editable var studioId:Int = 1;

  // On utilise une ressource calculée ou un slot d'observation

  // Méthode pour rafraîchir les données
  @:loaded 
  var slots:Array<Slot>= {
    remote.booking().getAvailableSlots(artistId, studioId, {date:selectedDate});  
  }
}