package players.aliens
{
   public class AlienState
   {
      
      protected var _alien:Alien = null;
      
      public function AlienState(param1:Alien)
      {
         super();
         this._alien = param1;
      }
      
      public function Enter() : void
      {
      }
      
      public function Update(param1:int) : void
      {
      }
      
      public function Leave() : void
      {
      }
      
      public function Reset() : void
      {
      }
      
      public function Destroy() : void
      {
         this._alien = null;
      }
   }
}

