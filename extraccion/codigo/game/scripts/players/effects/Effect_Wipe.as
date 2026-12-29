package players.effects
{
   import battle.Battle;
   
   public class Effect_Wipe extends Effect
   {
      
      public function Effect_Wipe(param1:Object, param2:int)
      {
         super(param1,param2);
      }
      
      override protected function InitializeEffect() : void
      {
         super.InitializeEffect();
         _target = TARGET_ENEMY;
         _inmediateConsumption = true;
         _affectsAt = Battle.STATE_UPDATE_EFFECTS_3;
         _isconsumedAt = Battle.STATE_UPDATE_EFFECTS_3;
         _hits = 1;
         _isAnnounceable = true;
      }
      
      override public function DoesEffect() : Boolean
      {
         var _loc1_:Vector.<Effect> = null;
         var _loc2_:Effect = null;
         var _loc3_:Boolean = false;
         _loc3_ = false;
         _loc1_ = _battle.GetEnemyAlienEffects();
         for each(_loc2_ in _loc1_)
         {
            if(_loc2_.target == Effect.TARGET_ME)
            {
               if(_loc2_.id != EffectsFactory.DAMAGE_REDUCTION)
               {
                  _loc3_ = true;
               }
            }
         }
         if(_loc3_)
         {
            if(_source == SOURCE_ITEM)
            {
               return true;
            }
            _chance = int(_effectData.chance);
            return Math.random() <= _chance / 100;
         }
         return false;
      }
      
      override protected function Affect() : void
      {
         var _loc1_:Vector.<Effect> = null;
         var _loc2_:Effect = null;
         super.Affect();
         _loc1_ = _battle.GetEnemyAlienEffects();
         for each(_loc2_ in _loc1_)
         {
            if(_loc2_.target == Effect.TARGET_ME)
            {
               if(_loc2_.id != EffectsFactory.DAMAGE_REDUCTION)
               {
                  _loc2_.Wipe();
               }
            }
         }
      }
   }
}

