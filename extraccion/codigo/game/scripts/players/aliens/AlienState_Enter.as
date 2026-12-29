package players.aliens
{
   import flash.events.Event;
   import view.LayerFactory;
   
   public class AlienState_Enter extends AlienState
   {
      
      public function AlienState_Enter(param1:Alien)
      {
         super(param1);
      }
      
      override public function Enter() : void
      {
         super.Enter();
         if(_alien.playerNumber == 1)
         {
            _alien.view.scaleX = 1;
            _alien.view.x = 240;
            _alien.view.y = 393;
         }
         else
         {
            _alien.view.scaleX = -1;
            _alien.view.x = 610;
            _alien.view.y = 393;
         }
         LayerFactory.Instance.GetLayer(LayerFactory.GAME).addChild(_alien.view);
         _alien.view.gotoAndStop("enter");
         _alien.view.addEventListener("enterEnd",this.onEnterEnd);
         Sfx.PlaySound("AlienEntrance",false);
      }
      
      private function onEnterEnd(param1:Event) : void
      {
         _alien.view.removeEventListener("enterEnd",this.onEnterEnd);
         _alien.SetState(Alien.ST_IDLE);
      }
      
      override public function Update(param1:int) : void
      {
         super.Update(param1);
      }
      
      override public function Destroy() : void
      {
         if(_alien != null)
         {
            if(_alien.view != null)
            {
               _alien.view.removeEventListener("enterEnd",this.onEnterEnd);
            }
            _alien = null;
         }
      }
   }
}

