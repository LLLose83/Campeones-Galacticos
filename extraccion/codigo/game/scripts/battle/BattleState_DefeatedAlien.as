package battle
{
   import players.aliens.Alien;
   
   public class BattleState_DefeatedAlien extends BattleState
   {
      
      internal var state:int;
      
      public function BattleState_DefeatedAlien(param1:Battle)
      {
         super(param1);
      }
      
      override public function Enter() : void
      {
         this.state = 1;
      }
      
      override public function Update(param1:int) : void
      {
         super.Update(param1);
         if(this.state == 1)
         {
            this.state = -1;
            if(this.AliensLeft())
            {
               _battle.ChooseNextAlien();
            }
            else
            {
               _battle.BattleIsOver();
            }
         }
      }
      
      private function AliensLeft() : Boolean
      {
         var _loc2_:Vector.<Alien> = null;
         var _loc3_:int = 0;
         var _loc1_:Boolean = false;
         _loc2_ = _battle.GetPlayerAliens(_battle.activePlayerNumber);
         _loc3_ = 0;
         while(_loc3_ < _loc2_.length && !_loc1_)
         {
            if(_loc2_[_loc3_].currentHp > 0)
            {
               _loc1_ = true;
            }
            else
            {
               _loc3_++;
            }
         }
         return _loc1_;
      }
   }
}

