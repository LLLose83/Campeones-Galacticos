package players.aliens
{
   import flash.events.Event;
   
   public class AlienState_Exit extends AlienState
   {
      
      public function AlienState_Exit(param1:Alien)
      {
         super(param1);
      }
      
      override public function Enter() : void
      {
         _alien.view.gotoAndStop("out");
         _alien.view.addEventListener("outEnd",this.onOutEnd);
         Sfx.PlaySound("AlienExit");
      }
      
      private function onOutEnd(param1:Event) : void
      {
         _alien.view.removeEventListener("outEnd",this.onOutEnd);
         _alien.SetState(Alien.ST_IDLE);
         if(_alien.view.parent != null)
         {
            _alien.view.parent.removeChild(_alien.view);
         }
      }
      
      override public function Destroy() : void
      {
         if(_alien != null)
         {
            if(_alien.view != null)
            {
               _alien.view.removeEventListener("outEnd",this.onOutEnd);
            }
            _alien = null;
         }
      }
   }
}

