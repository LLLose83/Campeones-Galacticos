package battle
{
   public class BattleState
   {
      
      protected var _battle:Battle = null;
      
      public function BattleState(param1:Battle)
      {
         super();
         this._battle = param1;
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
         this._battle = null;
      }
   }
}

