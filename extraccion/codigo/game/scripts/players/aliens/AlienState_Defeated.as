package players.aliens
{
   import flash.events.Event;
   
   public class AlienState_Defeated extends AlienState
   {
      
      public function AlienState_Defeated(param1:Alien)
      {
         super(param1);
      }
      
      override public function Enter() : void
      {
         _alien.view.gotoAndStop("killed");
         _alien.view.addEventListener("killEnd",this.onKillEnd);
         Sfx.PlaySound("AlienDefeated");
      }
      
      private function onKillEnd(param1:Event) : void
      {
         _alien.view.removeEventListener("killEnd",this.onKillEnd);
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
               _alien.view.removeEventListener("killEnd",this.onKillEnd);
            }
            _alien = null;
         }
      }
   }
}

