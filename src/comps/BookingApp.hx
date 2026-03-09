package comps;
import coconut.ui.View;


class BookingApp extends View {
  @:attr var state:BookingState;

  function render() 
    return <div class="app-layout">
      <header>
        <h1>Réservation Studio</h1>
        <input type="date" 
          value={formatISO(state.selectedDate)} 
          onchange={e -> updateDate(e.target.value)} />
      </header>
      <main>
      <switch{state.slots}>
    <case {Loading} > <p>Loading...</p>
    <case {Failure} >  <p>Une erreur est survenue.</p>
    <case {Done(slots)} >
       
          <div class="timeline">
            <for {slot in slots}>
              <div class="slot-card" onclick={book(slot)}>
                <span class="time">{formatTime(slot.start)}</span>
                <span class="duration">{getDuration(slot)} min</span>
              </div>
            </for>
          </div>
     </switch>
      </main>
    </div>
  ;

  function updateDate(val:String) {
    state.selectedDate = Date.fromString(val).getTime();
    state.refresh();
  }

  function book(s:model.Types.Slot) {
    trace('Tentative de réservation pour : ' + s.start);
    // Ici on appellera notre POST /book plus tard
  }

}