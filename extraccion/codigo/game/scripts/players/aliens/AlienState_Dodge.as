package players.aliens
{
   import flash.events.Event;
   
   public class AlienState_Dodge extends AlienState
   {
      
      public function AlienState_Dodge(param1:Alien)
      {
         super(param1);
      }
      
      override public function Enter() : void
      {
         _alien.view.gotoAndStop("miss");
         _alien.view.addEventListener("missEnd",this.onMissEnd);
         Sfx.PlaySound("AttackMissed");
      }
      
      private function onMissEnd(param1:Event) : void
      {
         _alien.view.removeEventListener("missEnd",this.onMissEnd);
         _alien.SetState(_alien.previousStateStr);
      }
      
      override public function Destroy() : void
      {
         if(_alien != null)
         {
            if(_alien.view != null)
            {
               _alien.view.removeEventListener("missEnd",this.onMissEnd);
            }
            _alien = null;
         }
      }
   }
}

