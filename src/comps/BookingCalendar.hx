class BookingCalendar extends coconut.ui.View {

    @:attr var slots:Array<Slot>;
    
    function render() 
      
            <div class="calendar-grid">
                <for {slot in slots}>
                    <button onclick={selectSlot(slot)}>
                        {DateTools.format(slot.start, "%H:%M")}
                    </button>
                </for>
            </div>
        ;
    
}