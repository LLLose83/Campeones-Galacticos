package players.aliens
{
   import flash.events.Event;
   
   public class AlienState_Hit_Alter extends AlienState
   {
      
      public function AlienState_Hit_Alter(param1:Alien)
      {
         super(param1);
      }
      
      override public function Enter() : void
      {
         _alien.PlayHitSound();
         _alien.view.gotoAndStop("poisonHitted");
         _alien.view.addEventListener("hitEnd",this.onHitEnded);
      }
      
      private function onHitEnded(param1:Event) : void
      {
         _alien.view.removeEventListener("hitEnd",this.onHitEnded);
         this.CheckHP();
      }
      
      private function CheckHP() : void
      {
         if(_alien.currentHp <= 0)
         {
            _alien.SetState(Alien.ST_DEFEATED);
         }
         else
         {
            _alien.SetState(_alien.previousStateStr);
         }
      }
      
      override public function Destroy() : void
      {
         if(_alien != null)
         {
            if(_alien.view != null)
            {
               _alien.view.removeEventListener("hitEnd",this.onHitEnded);
            }
            _alien = null;
         }
      }
   }
}

